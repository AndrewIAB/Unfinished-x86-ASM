import os

path_dir = "C:\\Users\\100058011\\source\\repos\\Project1\\build\\"
qemu = f"{path_dir}qemu\\qemu-system-x86_64.exe"
command = [
    qemu,
    #"-boot menu=on",
    "-fda bin\\boot.bin",
    #"-drive file=bin\\boot.bin,format=raw,index=0,media=disk",
    #"-drive file=bin\\boot.bin,index=1,if=floppy,format=raw",
    "-m 1M",
    "-vga qxl",
]

print('\n'.join(command))

print("\n====================")
os.system(" ".join(command))
print("====================\n")

input("ENTER to continue")

#import subprocess
#process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
#out, err = process.communicate()
#print(out.decode("ascii"))
