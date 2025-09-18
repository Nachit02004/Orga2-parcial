extern malloc
extern memcpy
extern free
extern pprint

section .rodata
; Acá se pueden poner todas las máscaras y datos que necesiten para el ejercicio

section .text
; Marca un ejercicio como aún no completado (esto hace que no corran sus tests)
FALSE EQU 0
; Marca un ejercicio como hecho
TRUE  EQU 1

; Marca el ejercicio 1A como hecho (`true`) o pendiente (`false`).
;
; Funciones a implementar:
;   - optimizar
global EJERCICIO_2A_HECHO
EJERCICIO_2A_HECHO: db TRUE ; Cambiar por `TRUE` para correr los tests.

; Marca el ejercicio 1B como hecho (`true`) o pendiente (`false`).
;
; Funciones a implementar:
;   - contarCombustibleAsignado
global EJERCICIO_2B_HECHO
EJERCICIO_2B_HECHO: db FALSE ; Cambiar por `TRUE` para correr los tests.

; Marca el ejercicio 1C como hecho (`true`) o pendiente (`false`).
;
; Funciones a implementar:
;   - modificarUnidad
global EJERCICIO_2C_HECHO
EJERCICIO_2C_HECHO: db FALSE ; Cambiar por `TRUE` para correr los tests.

;########### ESTOS SON LOS OFFSETS Y TAMAÑO DE LOS STRUCTS
; Completar las definiciones (serán revisadas por ABI enforcer):
ATTACKUNIT_CLASE EQU 0
ATTACKUNIT_COMBUSTIBLE EQU 12
ATTACKUNIT_REFERENCES EQU 14
ATTACKUNIT_SIZE EQU 16
;
; [c c c c | c c c c]
; [c c c # | o o r #]
; [_ _ _ _ | _ _ _ _]
MAP_SIZE EQU 255*255


global optimizar
optimizar:
	; Te recomendamos llenar una tablita acá con cada parámetro y su
	; ubicación según la convención de llamada. Prestá atención a qué
	; valores son de 64 bits y qué valores son de 32 bits o 8 bits.
	;
	; r/m64 = mapa_t           mapa
	; r/m64 = attackunit_t*    compartida
	; r/m64 = uint32_t*        fun_hash(attackunit_t*)
	
	; RDI -> mapa_t que es attackunit_t* (*)[255]
	; RSI -> attackunit_t* compartida
	; RDX -> fun_hash
	push rbp
	mov rbp, rsp
	sub rsp, 8
	push rbx
	push r12
	push r13
	push r14
	push r15
	
	mov rbx, rdi ; mapa_t osea attackunit* (*)[255]
	mov r15, rsi ; unidad compartida
	mov r14, rdx ; func de hash

	xor r12, r12

	.loop:
	mov r13, QWORD [rbx + r12*8]
	test r13, r13
	jz .incloop

	cmp r13, r15
	je .incloop
	
	mov rdi, r13
	call r14
	mov DWORD [rbp - 8], eax

	mov rdi, r15
	call r14
	cmp eax, DWORD [rbp - 8]
	jne .incloop

	inc BYTE [r15 + ATTACKUNIT_REFERENCES]
	dec BYTE [r13 + ATTACKUNIT_REFERENCES]
	mov al, [r13 + ATTACKUNIT_REFERENCES]
	cmp al, 0
	jne .incloop

	mov QWORD [rbx + r12*8], r15
	mov rdi, r13
	call free
	.incloop:
	inc r12
	cmp r12, MAP_SIZE
	jl .loop

	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx
	add rsp, 8
	pop rbp
	ret

global contarCombustibleAsignado
contarCombustibleAsignado:
	; r/m64 = mapa_t           mapa
	; r/m64 = uint16_t*        fun_combustible(char*)
	ret

global modificarUnidad
modificarUnidad:
	; r/m64 = mapa_t           mapa
	; r/m8  = uint8_t          x
	; r/m8  = uint8_t          y
	; r/m64 = void*            fun_modificar(attackunit_t*)
	ret
