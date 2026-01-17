default rel
global main
%include "inc.s"
    ; rcx rdx r8 r9
    ; CVTSI2SD int to double
    ; CVTTSD2SI flaot to int
section .data
    debug_str: db "%i",10 ,0
    reset_str: db 0x1B, "[H", 0
    hide_cur: db 0x1B, "[?25l", 0
    show_cur: db 0x1B, "[?25h", 0
    blocks: dw 0x2588, 0x2588
    space: dw 0x0020, 0x0020
    newline: dw 0x000A
    std: dq 0     ; output descriptor
        dq 0, 0
    update: dq 0  ; update traker (to avoid unneeded updates) (int)
        dq 0, 0
    vcx: dq 0.0   ; the real part of the c value (double)
    vcy: dq 0.0   ; the imag part of the c value (double)
    vzx: dq 0.0   ; the real part of the z value (double)
    vzy: dq 0.0   ; the imag part of the z value (double)
    vdx: dq 0.0   ; the x offset value (double)
    vdy: dq 0.0   ; the y offset value (double)
    vabs: dq 0.0  ; the absulute value  (double)
    zoom: dq 1.0  ; the zoom value  (double)
    

section .text
main:
    sub rsp, 40
    mov rcx, -11
    call GetStdHandle
    mov [std], rax

    lea rcx, [hide_cur]
    xor eax, eax
    call printf
    xor rax, rax

    RunLoop:

        mov eax, dword [update]
        cmp eax, 1
        je SkipRunLoop

        lea rcx, [reset_str]
        xor eax, eax
        call printf
        xor rax, rax

        mov rdi, 0 ; j
        J_loop:
            mov rsi, 0 ; i
            I_loop:
                
                ; cx = ( (i/16.) - 1.0 ) / zoom - dx;
                ; cy = ( (j/16.) - 1.0 ) / zoom - dy;
                mov rax, rsi
                mov rbx, rdi
                call load_c_values

                ; zx = 0.;
                mov rcx, 0
                CVTSI2SD xmm6, rcx
                movq [vzx], xmm6

                ; zy = 0.;
                mov rcx, 0
                CVTSI2SD xmm6, rcx
                movq [vzy], xmm6

                mov rbx, 0
                K_loop:
                    call compute_itteration
                    
                    call get_abs
                    movsd xmm9, [vabs]
                    mov rcx, 4
                    CVTSI2SD xmm8, rcx
                    ucomisd xmm8, xmm9
                    jbe K_exit

                    inc rbx
                    cmp rbx, 255
                    jl K_loop


                K_exit:
                call get_abs
                movsd xmm9, [vabs]
                mov rcx, 4
                CVTSI2SD xmm8, rcx
                ucomisd xmm8, xmm9
                jae blk

                call print_space
                jmp noblk
                blk:
                    call print_block
                noblk:
                    
                inc rsi
                cmp rsi, 0x20 ; 32
                jl I_loop ; i < 32
            call print_nl
            inc rdi
            cmp rdi, 0x20 ; 32
            jl J_loop ; j < 32

            mov qword [update], 0

        SkipRunLoop:
            mov rcx, 0x1B
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            jne LeaveLoop

            mov rcx, 'W'
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            je SkipUp

            mov rax, 1
            CVTSI2SD xmm1, rax
            mov rax, 10
            CVTSI2SD xmm2, rax
            divsd xmm1, xmm2

            movsd xmm2, [zoom]
            divsd xmm1, xmm2

            movsd xmm2, [vdy]
            addsd xmm1, xmm2

            movsd [vdy], xmm1
        
            mov qword [update], 0

        SkipUp:
            mov rcx, 'S'
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            je SkipDown

            mov rax, 1
            CVTSI2SD xmm1, rax
            mov rax, 10
            CVTSI2SD xmm2, rax
            divsd xmm1, xmm2

            movsd xmm2, [zoom]
            divsd xmm1, xmm2

            movsd xmm2, [vdy]
            subsd xmm2, xmm1

            movsd [vdy], xmm2
            
            mov qword [update], 0

        SkipDown:
            mov rcx, 'D'
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            je SkipRight

            mov rax, 1
            CVTSI2SD xmm1, rax
            mov rax, 10
            CVTSI2SD xmm2, rax
            divsd xmm1, xmm2

            movsd xmm2, [zoom]
            divsd xmm1, xmm2

            movsd xmm2, [vdx]
            subsd xmm2, xmm1

            movsd [vdx], xmm2
            
            mov qword [update], 0
        
        SkipRight:
            mov rcx, 'A'
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            je SkipLeft

            mov rax, 1
            CVTSI2SD xmm1, rax
            mov rax, 10
            CVTSI2SD xmm2, rax
            divsd xmm1, xmm2

            movsd xmm2, [zoom]
            divsd xmm1, xmm2

            movsd xmm2, [vdx]
            addsd xmm2, xmm1

            movsd [vdx], xmm2
            
            mov qword [update], 0

        SkipLeft:
            mov rcx, 0xBB
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            je SkipZoomIn

            mov rax, 105
            CVTSI2SD xmm1, rax
            mov rax, 100
            CVTSI2SD xmm2, rax
            divsd xmm1, xmm2

            movsd xmm2, [zoom]
            mulsd xmm2, xmm1

            movsd [zoom], xmm2
            
            mov qword [update], 0
        
        SkipZoomIn:
            mov rcx, 0xBD
            call GetAsyncKeyState
            and rax, 0x8000
            cmp rax, 0
            je SkipZoomOut

            mov rax, 105
            CVTSI2SD xmm1, rax
            mov rax, 100
            CVTSI2SD xmm2, rax
            divsd xmm1, xmm2

            movsd xmm2, [zoom]
            divsd xmm2, xmm1

            movsd [zoom], xmm2
            
            mov qword [update], 0
        
        SkipZoomOut:

        mov rcx, 10
        call Sleep
        jmp RunLoop
    
    LeaveLoop:
    lea rcx, [show_cur]
    xor eax, eax
    call printf
    xor rax, rax

    add rsp, 40
    xor eax, eax
    ret

print_block:
    sub rsp, 40
    mov rcx, [std]
    lea rdx, [blocks]
    mov r8d, 2
    mov r9d, 0
    push 0
    call WriteConsoleW
    pop rax
    xor rax, rax
    add rsp, 40
    ret

print_space:
    sub rsp, 40
    mov rcx, [std]
    lea rdx, [space]
    mov r8d, 2
    mov r9d, 0
    push 0
    call WriteConsoleW
    pop rax
    xor rax, rax
    add rsp, 40
    ret

print_nl:
    sub rsp, 40
    mov rcx, [std]
    lea rdx, [newline]
    mov r8d, 1
    mov r9d, 0
    push 0
    call WriteConsoleW
    pop rax
    xor rax, rax
    add rsp, 40
    ret

load_c_values:
    ; rax has i
    ; cx = ( (i/16.) - 1.0 ) / zoom - dx;
    
    ; rbx has j
    ; cy = ( (j/16.) - 1.0 ) / zoom - dy;

; --------------------------------------------------------------------
    ; cx = ( (i/16.) - 1.0 ) / zoom - dx

    ; i/16.
    CVTSI2SD xmm6, rax
    mov rcx, 16
    CVTSI2SD xmm7, rcx
    divsd xmm6, xmm7 ; (i/16.) in xmm6

    ; (i/16.) - 1.0
    mov rcx, 1
    CVTSI2SD xmm7, rcx
    subsd xmm6, xmm7 ; (i/16.) - 1.0 in xmm6

    ; ( (i/16.) - 1.0 ) / zoom
    movq xmm7, [zoom]
    divsd xmm6, xmm7 ; ( (i/16.) - 1.0 ) / zoom in xmm6

    ; ( (i/16.) - 1.0 ) / zoom - dx
    movq xmm7, [vdx]
    subsd xmm6, xmm7 ; ( (i/16.) - 1.0 ) / zoom - dx

    movq [vcx], xmm6 ; cx = ( (i/16.) - 1.0 ) / zoom - dx
; --------------------------------------------------------------------

; --------------------------------------------------------------------
    ; cy = ( (j/16.) - 1.0 ) / zoom - dy

    ; i/16.
    CVTSI2SD xmm6, rbx
    mov rcx, 16
    CVTSI2SD xmm7, rcx
    divsd xmm6, xmm7 ; (j/16.) in xmm6

    ; (j/16.) - 1.0
    mov rcx, 1
    CVTSI2SD xmm7, rcx
    subsd xmm6, xmm7 ; (j/16.) - 1.0 in xmm6

    ; ( (j/16.) - 1.0 ) / zoom
    movq xmm7, [zoom]
    divsd xmm6, xmm7 ; ( (j/16.) - 1.0 ) / zoom in xmm6

    ; ( (j/16.) - 1.0 ) / zoom - dy
    movq xmm7, [vdy]
    subsd xmm6, xmm7 ; ( (j/16.) - 1.0 ) / zoom - dy in xmm6

    movq [vcy], xmm6 ; cy = ( (j/16.) - 1.0 ) / zoom - dy
; --------------------------------------------------------------------

    ret

compute_itteration:
; -------------------------------------------------------------------
    ; zx = zx*zx - zy*zy + cx;

    ; zx*zx
    movq xmm1, [vzx]
    mulsd xmm1, xmm1 ; zx*zx in xmm1

    ; zy*zy
    movq xmm2, [vzy]
    mulsd xmm2, xmm2 ; zy*zy in xmm2

    subsd xmm1, xmm2 ; zx*zx - zy*zy in xmm1

    addsd xmm1, [vcx] ; zx*zx - zy*zy + cx in xmm1

    movq xmm0, xmm1 ; zx*zx - zy*zy + cx set to xmm0, as zx is needed
; --------------------------------------------------------------------
    ; zy = 2.*zx*zy + cy;

    ; zx*zy
    movq xmm1, [vzx]
    mulsd xmm1, [vzy]

    ; 2.*zx*zy
    addsd xmm1, xmm1

    ; 2.*zx*zy + cy
    addsd xmm1, [vcy]
; --------------------------------------------------------------------

    ; moving the new z values
    movq [vzx], xmm0
    movq [vzy], xmm1

    ret

get_abs:
    ; zx*zx + zy*zy in xmm9
    
    ; zx*zx
    movq xmm1, [vzx]
    mulsd xmm1, xmm1 ; zx*zx in xmm1

    ; zy*zy
    movq xmm2, [vzy]
    mulsd xmm2, xmm2 ; zy*zy in xmm2

    movq xmm9, xmm1
    addsd xmm9, xmm2 ; zx*zx + zy*zy in xmm9
    
    movsd [vabs], xmm9

    ret
