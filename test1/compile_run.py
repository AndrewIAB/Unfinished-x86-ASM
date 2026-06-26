compile_py = open("compile.py")
run_py = open("run.py")

exec(compile_py.read())
print()
exec(run_py.read())

compile_py.close()
run_py.close()
