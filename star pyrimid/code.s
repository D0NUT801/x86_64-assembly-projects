extern printf
extern exit

section .note.GNU-stack

section .data
    nl  db 10, 0
    sttr  db "*", 0
    spac db " ",0

    i dq 1
    j dq 0

section .text
global main

main:
    mov rax, [i]
    cmp rax, 100
    jge main.exit
    mov qword [j], qword 0
    .lop1:
        mov rbx, [j]
        inc rbx
        mov [j], rbx
        mov rax, [i]
        mov rbx, 100
        sub rbx, rax
        sar rbx, 1
        mov rax, rbx
        mov rbx, [j]
        cmp rax, rbx
        jl .out1
        call space
        jmp .lop1
    .out1:
    mov qword [j], qword 0
    .lop2:
        mov rbx, [j]
        inc rbx
        mov [j], rbx
        mov rax, [i]
        mov rbx, [j]
        cmp rax, rbx
        jl .out2
        call star
        jmp .lop2
    .out2:
    mov rax, [i]
    add rax, 2
    mov [i], rax
    call newline
    jmp main
    
    
.exit:
    xor rdi, rdi
    call exit
    
star:
    mov rdi, sttr
    call printf
    ret

space:
    mov rdi, spac
    call printf
    ret

newline:
    mov rdi, nl
    call printf
    ret
