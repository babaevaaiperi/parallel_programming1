#include <iostream>
#include <fstream>
#include <vector>
#include <cstdlib>
#include <iomanip>
#include <cuda_runtime.h>

using namespace std;

#define BLOCK_SIZE 16

__global__ void multiplyMatrixKernel(const double* A, const double* B, double* C, int n) {
    __shared__ double As[BLOCK_SIZE][BLOCK_SIZE];
    __shared__ double Bs[BLOCK_SIZE][BLOCK_SIZE];

    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    double val = 0.0;

    for (int t = 0; t < (n + BLOCK_SIZE - 1) / BLOCK_SIZE; ++t) {
        if (row < n && (t * BLOCK_SIZE + threadIdx.x) < n)
            As[threadIdx.y][threadIdx.x] = A[row * n + t * BLOCK_SIZE + threadIdx.x];
        else
            As[threadIdx.y][threadIdx.x] = 0.0;

        if (col < n && (t * BLOCK_SIZE + threadIdx.y) < n)
            Bs[threadIdx.y][threadIdx.x] = B[(t * BLOCK_SIZE + threadIdx.y) * n + col];
        else
            Bs[threadIdx.y][threadIdx.x] = 0.0;

        __syncthreads();

        #pragma unroll
        for (int i = 0; i < BLOCK_SIZE; ++i)
            val += As[threadIdx.y][i] * Bs[i][threadIdx.x];

        __syncthreads();
    }

    if (row < n && col < n) C[row * n + col] = val;
}

int main(int argc, char* argv[]) {
    int blockSize = (argc > 1) ? atoi(argv[1]) : 16;

    ifstream fA("matrix_a.txt"), fB("matrix_b.txt");
    if (!fA.is_open() || !fB.is_open()) { cerr << "Error: files not found" << endl; return 1; }

    int n; fA >> n; fB >> n;
    vector<double> A(n * n), B(n * n), C(n * n, 0.0);
    for (int i = 0; i < n * n; ++i) fA >> A[i];
    for (int i = 0; i < n * n; ++i) fB >> B[i];
    fA.close(); fB.close();

    double *dA, *dB, *dC;
    size_t bytes = n * n * sizeof(double);
    cudaMalloc(&dA, bytes); cudaMalloc(&dB, bytes); cudaMalloc(&dC, bytes);
    cudaMemcpy(dA, A.data(), bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B.data(), bytes, cudaMemcpyHostToDevice);

    dim3 block(blockSize, blockSize);
    dim3 grid((n + blockSize - 1) / blockSize, (n + blockSize - 1) / blockSize);

    multiplyMatrixKernel<<<grid, block>>>(dA, dB, dC, n);
    cudaDeviceSynchronize();

    cudaMemcpy(C.data(), dC, bytes, cudaMemcpyDeviceToHost);

    ofstream out("result_cpp.txt");
    out << setprecision(10) << n << endl;
    for (int i = 0; i < n; i++) { for (int j = 0; j < n; j++) out << C[i * n + j] << " "; out << endl; }
    out.close();

    cudaFree(dA); cudaFree(dB); cudaFree(dC);
    return 0;
}
