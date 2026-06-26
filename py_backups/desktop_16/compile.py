import os

path_dir = "C:\\Users\\100058011\\source\\repos\\Project1\\build\\"
nasm = f"{path_dir}nasm\\nasm.exe"

def compile_asm(file_in, file_out):
    command = [nasm, file_in, "-o", file_out]

    print('\n'.join(command))

    print()
    print("====================")
    os.system(" ".join(command))
    print("====================")
    print()

compile_asm("asm\\bootsect.asm", "bin\\bootsect.bin")
compile_asm("asm\\bootloader.asm", "bin\\bootloader.bin")
compile_asm("asm\\installer\\installer.asm", "bin\\installer.bin")

input("ENTER to continue")

"""
print("Generating disk image")
print()

print("====================")

try:
    gen_disk_py = open("gen_disk.py")
    exec(gen_disk_py.read())
    gen_disk_py.close()
except Exception as e:
    print(e)

print("====================")
print()

input("ENTER to continue")
"""

#import subprocess
#process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
#out, err = process.communicate()
#print(out.decode("ascii"))
