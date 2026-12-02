#include <cstdio>
#include <thread>
#include <vector>

extern void mandelbrotSerial(float x0, float y0, float x1, float y1,
                             int width, int height, int startRow, int numRows,
                             int maxIterations, int output[]);

struct Args {
    float x0, y0, x1, y1;
    int width, height, startRow, numRows, maxIterations;
    int* output;
};

void workerThreadStart(void* arg) {
    Args* args = (Args*)arg;
    mandelbrotSerial(args->x0, args->y0, args->x1, args->y1,
                     args->width, args->height, args->startRow, args->numRows,
                     args->maxIterations, args->output);
}

void mandelbrotThread(int numThreads,
                      float x0, float y0, float x1, float y1,
                      int width, int height,
                      int maxIterations,
                      int output[]) {
    
    std::vector<std::thread> threads;
    int rowsPerThread = height / numThreads;
    std::vector<Args> args(numThreads);
    
    for (int i = 0; i < numThreads; i++) {
        args[i].x0 = x0;
        args[i].y0 = y0;
        args[i].x1 = x1;
        args[i].y1 = y1;
        args[i].width = width;
        args[i].height = height;
        args[i].startRow = i * rowsPerThread;
        args[i].numRows = (i == numThreads - 1) ? (height - i * rowsPerThread) : rowsPerThread;
        args[i].maxIterations = maxIterations;
        args[i].output = output;
        
        threads.push_back(std::thread(workerThreadStart, &args[i]));
    }
    
    for (auto& t : threads) {
        t.join();
    }
}
