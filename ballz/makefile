all:
	@nasm -f win64 code.s -o amain.obj
	@x86_64-w64-mingw32-gcc -O3 amain.obj -g -no-pie -o amain -Iinclude lib/libraylib.a -lopengl32 -lgdi32 -lwinmm 
	@del amain.obj
