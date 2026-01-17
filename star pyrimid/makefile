all:
	@nasm -f elf64 code.s -o prog.a
	@gcc -no-pie -o prog prog.a
	@./prog
	@rm -rf prog prog.a
