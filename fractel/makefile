all:
	@nasm -f win64 code.s -o amain.obj -g
	@gcc amain.obj -no-pie -o amain -g
	@del -rf amain.obj
