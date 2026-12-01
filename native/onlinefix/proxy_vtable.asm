; OnlineFix64 proxy vtable forwarders with per-slot logging
; Each slot:
;   1. save proxy this (RCX) and slot number (RDX)
;   2. call LogSlot(self, slot)
;   3. restore proxy this, load original object pointer from [this+0x18]
;   4. set RCX = original object (correct 'this' for the real function)
;   5. load original vtable from [original object]
;   6. jmp to original vtable slot

EXTERN LogSlot: PROC

.code

Slot0 PROC
    push rcx
    mov rdx, 0
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]   ; rax = original object pointer
    mov rcx, rax           ; rcx = original 'this'
    mov rax, [rax]         ; rax = original vtable
    jmp qword ptr [rax + 0*8]
Slot0 ENDP

Slot1 PROC
    push rcx
    mov rdx, 1
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 1*8]
Slot1 ENDP

Slot2 PROC
    push rcx
    mov rdx, 2
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 2*8]
Slot2 ENDP

Slot3 PROC
    push rcx
    mov rdx, 3
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 3*8]
Slot3 ENDP

Slot4 PROC
    push rcx
    mov rdx, 4
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 4*8]
Slot4 ENDP

Slot5 PROC
    push rcx
    mov rdx, 5
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 5*8]
Slot5 ENDP

Slot6 PROC
    push rcx
    mov rdx, 6
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 6*8]
Slot6 ENDP

Slot7 PROC
    push rcx
    mov rdx, 7
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 7*8]
Slot7 ENDP

Slot8 PROC
    push rcx
    mov rdx, 8
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 8*8]
Slot8 ENDP

Slot9 PROC
    push rcx
    mov rdx, 9
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 9*8]
Slot9 ENDP

Slot10 PROC
    push rcx
    mov rdx, 10
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 10*8]
Slot10 ENDP

Slot11 PROC
    push rcx
    mov rdx, 11
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 11*8]
Slot11 ENDP

Slot12 PROC
    push rcx
    mov rdx, 12
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 12*8]
Slot12 ENDP

Slot13 PROC
    push rcx
    mov rdx, 13
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 13*8]
Slot13 ENDP

Slot14 PROC
    push rcx
    mov rdx, 14
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 14*8]
Slot14 ENDP

Slot15 PROC
    push rcx
    mov rdx, 15
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 15*8]
Slot15 ENDP

Slot16 PROC
    push rcx
    mov rdx, 16
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 16*8]
Slot16 ENDP

Slot17 PROC
    push rcx
    mov rdx, 17
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 17*8]
Slot17 ENDP

Slot18 PROC
    push rcx
    mov rdx, 18
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 18*8]
Slot18 ENDP

Slot19 PROC
    push rcx
    mov rdx, 19
    call LogSlot
    pop rcx
    mov rax, [rcx + 18h]
    mov rcx, rax
    mov rax, [rax]
    jmp qword ptr [rax + 19*8]
Slot19 ENDP

END
PY