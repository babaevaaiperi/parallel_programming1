import matplotlib.pyplot as plt

threads = [1, 2, 4, 8]
speedup = [1.00, 2.00, 2.42, 3.93]

plt.figure(figsize=(8, 5))
plt.plot(threads, speedup, marker='o', linestyle='-', color='g')
plt.title('Ускорение генерации фрактала Мандельброта (std::thread)')
plt.xlabel('Количество потоков')
plt.ylabel('Ускорение (Speedup)')
plt.xticks(threads)
plt.grid(True)
plt.savefig('graph_speedup.png')
print("График graph_speedup.png создан!")
