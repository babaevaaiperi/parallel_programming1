import matplotlib.pyplot as plt

blocks = [8, 16, 32]
times_block = [0.074, 0.072, 0.069]

sizes = [256, 512, 1024]
times_size = [0.072, 0.195, 0.670]

plt.figure(figsize=(8, 5))
plt.plot(blocks, times_block, marker='o', linestyle='-', color='b')
plt.title('Влияние размера блока на время (матрица 256x256)')
plt.xlabel('Размер блока (потоки x потоки)')
plt.ylabel('Время выполнения (сек)')
plt.xticks(blocks)
plt.grid(True)
plt.savefig('graph_blocksize.png')
print("Создан graph_blocksize.png")

plt.figure(figsize=(8, 5))
plt.plot(sizes, times_size, marker='s', linestyle='-', color='r')
plt.title('Влияние размера матрицы на время (блок 16x16)')
plt.xlabel('Размер матрицы (NxN)')
plt.ylabel('Время выполнения (сек)')
plt.xticks(sizes)
plt.grid(True)
plt.savefig('graph_size.png')
print("Создан graph_size.png")
