import os

qemu = f"qemu-system-x86_64"
command = [qemu, "-drive", "file=main.bin,format=raw,index=0,media=disk"]

print('\n'.join(command))

print("\n====================")
os.system(" ".join(command))
print("====================\n")

input("ENTER to continue")

#import subprocess
#process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
#out, err = process.communicate()
#print(out.decode("ascii"))
