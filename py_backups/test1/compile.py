import os

path_dir = "C:\\Users\\100058011\\source\\repos\\Project1\\build\\"
nasm = f"{path_dir}nasm\\nasm.exe"

def compile_asm(file_in, file_out):
    command = [nasm, file_in, "-o", file_out]

    print('\n'.join(command))

    print("\n====================")
    os.system(" ".join(command))
    print("====================\n")

compile_asm("kernel/kernel.asm", "kernel.bin")
compile_asm("boot/bootloader.asm", "main.bin")

input("ENTER to continue")

#import subprocess
#process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
#out, err = process.communicate()
#print(out.decode("ascii"))
