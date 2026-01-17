default rel
global main
%include "inc.s"
    ; rcx rdx r8 r9
    ; CVTSI2SS int to flaot
    ; CVTTSS2SI flaot to int

section .data
    title: db "hello world!", 0
    print: db "%i", 10, 0
    ten: dd 10.0
    x: dd 250.0
    y: dd 250.0
    vx: dd 200.0
    vy: dd 100.0
    fps: dd 0.0

section .text
main:
    sub rsp, 40

    mov rcx, 500
    mov rdx, 500
    lea r8, [title]
    call InitWindow
    xor rax, rax

    mov rcx, 120
    call SetTargetFPS
    xor rax, rax

    mov rcx, 600
    mov rdx, 200
    call SetWindowPosition
    xor rax, rax

.loop:
    call WindowShouldClose
    test al, al
    jne .end

    call BeginDrawing

    mov rcx, 0xFF000000
    call ClearBackground
    
    CVTTSS2SI  rcx , [x]
    CVTTSS2SI  rdx , [y]
    movss      xmm2, [ten]
    mov        r9  , 0xFFFFFFFF
    call       DrawCircle

    call EndDrawing

    call update

    jmp .loop
    
.end:
    xor rax, rax
    call CloseWindow
    xor rax, rax
    add rsp, 40
    ret

update:
    sub rsp, 40

    call GetFrameTime
    movss [fps], xmm0

    movss xmm0, [vx]
    mulss xmm0, [fps]
    addss xmm0, [x]
    movss [x], xmm0

    movss xmm0, [vy]
    mulss xmm0, [fps]
    addss xmm0, [y]
    movss [y], xmm0

    CVTTSS2SI rax, [x]
    cmp rax, 490
    jge invertVX

    CVTTSS2SI rax, [x]
    cmp rax, 10
    jle invertVX

    jmp skipX

    invertVX:
        
    mov rax, -1
    CVTSI2SS xmm0, rax
    movss xmm1, [vx]
    mulss xmm0, xmm1
    movss [vx], xmm0

    skipX:
    
    CVTTSS2SI rax, [y]
    cmp rax, 490
    jge invertVY

    CVTTSS2SI rax, [y]
    cmp rax, 10
    jle invertVY

    jmp skipY

    invertVY:
        
    mov rax, -1
    CVTSI2SS xmm0, rax
    movss xmm1, [vy]
    mulss xmm0, xmm1
    movss [vy], xmm0

    skipY:

    movss xmm0, [vx]
    mulss xmm0, [fps]
    addss xmm0, [x]
    movss [x], xmm0

    movss xmm0, [vy]
    mulss xmm0, [fps]
    addss xmm0, [y]
    movss [y], xmm0
    
    add rsp, 40
    ret