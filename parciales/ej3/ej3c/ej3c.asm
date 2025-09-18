extern malloc
extern memcpy
extern strcmp

section .rodata
	STRUCT_ESTADISTICAS_INIT: db 0,0,0,0,0,0,0
	CLT: db "CLT", 0
	RBO: db "RBO", 0
	KSC: db "KSC", 0
	KDT: db "KDT", 0

;########### SECCION DE DATOS
section .data

;########### SECCION DE TEXTO (PROGRAMA)
section .text
; Completar las definiciones (serán revisadas por ABI enforcer):
USUARIO_ID_OFFSET EQU 0
USUARIO_NIVEL_OFFSET EQU 4
USUARIO_SIZE EQU 8

CASO_CATEGORIA_OFFSET EQU 0
CASO_ESTADO_OFFSET EQU 4
CASO_USUARIO_OFFSET EQU 8
CASO_SIZE EQU 16

SEGMENTACION_CASOS0_OFFSET EQU 0
SEGMENTACION_CASOS1_OFFSET EQU 8
SEGMENTACION_CASOS2_OFFSET EQU 16
SEGMENTACION_SIZE EQU 24

ESTADISTICAS_CLT_OFFSET EQU 0
ESTADISTICAS_RBO_OFFSET EQU 1
ESTADISTICAS_KSC_OFFSET EQU 2
ESTADISTICAS_KDT_OFFSET EQU 3
ESTADISTICAS_ESTADO0_OFFSET EQU 4
ESTADISTICAS_ESTADO1_OFFSET EQU 5
ESTADISTICAS_ESTADO2_OFFSET EQU 6
ESTADISTICAS_SIZE EQU 7

global calcular_estadisticas

;estadistica_t* calcular_estadisticas(caso_t* arreglo_casos, int largo, uint32_t usuario_id)
calcular_estadisticas:
	; rdi -> caso_t* arr de casos
	; esi -> int largo
	; edx -> uint32_t id_usuario
	push rbp
	mov rbp, rsp

	push rbx
	push r12
	push r13
	push r14 ; va a tener el estadistica_t*
	
	mov rbx, rdi
	mov r12d, esi
	mov r13d, edx

	; inicializo todas la estadisticas en 0.
	mov rdi, ESTADISTICAS_SIZE
	call malloc
	mov r14, rax
	mov rdi, rax
	lea rsi, [rel STRUCT_ESTADISTICAS_INIT]
	mov rdx, ESTADISTICAS_SIZE
	call memcpy

	test r12d, r12d
	jz .fin

	; contar en general
	mov rdi, rbx
	mov rsi, r14
	mov edx, r12d
	mov ecx, r13d
	call contar_total_casos_por_usuario

	.fin:
	mov rax, r14

	pop r14
	pop r13
	pop r12
	pop rbx

	pop rbp
	ret

; rdi -> caso_t* casos 
; rsi -> estadisticas_t*
; edx -> largo
; ecx -> id_usuario
contar_total_casos_por_usuario:
	; se puede asumir que largo > 0
	push rbp
	mov rbp, rsp
	sub rsp, 8
	push rbx
	push r12
	push r13
	push r14
	push r15

	mov rbx, rdi ; caso_t*
	mov r14, rsi ; estadisticas_t*
	mov r12d, edx ; largo
	mov r15d, ecx ; id_usuario

	.loop:
	test r15d, r15d
	jz .contar_caso
	mov rdi, QWORD [rbx + CASO_USUARIO_OFFSET]
	mov esi, DWORD [rdi + USUARIO_ID_OFFSET]
	cmp r15d, esi
	jne .inc_loop

	.contar_caso:

	.prueba_CLT:
	lea rdi, [rbx + CASO_CATEGORIA_OFFSET]
	lea rsi, [rel CLT]
	call strcmp
	mov r9, ESTADISTICAS_CLT_OFFSET
	test rax, rax
	jz .hubo_caso_categoria

	.prueba_RBO:
	lea rdi, [rbx + CASO_CATEGORIA_OFFSET]
	lea rsi, [rel RBO]
	call strcmp
	mov r9, ESTADISTICAS_RBO_OFFSET
	test rax, rax
	jz .hubo_caso_categoria

	.prueba_KSC:
	lea rdi, [rbx + CASO_CATEGORIA_OFFSET]
	lea rsi, [rel KSC]
	call strcmp
	mov r9, ESTADISTICAS_KSC_OFFSET
	test rax, rax
	jz .hubo_caso_categoria

	.prueba_KDT:
	lea rdi, [rbx + CASO_CATEGORIA_OFFSET]
	lea rsi, [rel KDT]
	call strcmp
	mov r9, ESTADISTICAS_KDT_OFFSET
	test rax, rax
	jz .hubo_caso_categoria
	
	jmp .prueba_estado
	.hubo_caso_categoria:

	inc BYTE [r14 + r9]

	;
	;
	;

	.prueba_estado:
	mov eax, DWORD [rbx + CASO_ESTADO_OFFSET]

	.estado_0:
	cmp eax, 0
	jne .estado_1
	mov r9, ESTADISTICAS_ESTADO0_OFFSET
	jmp .inc_estado

	.estado_1:
	cmp eax, 1
	jne .estado_2
	mov r9, ESTADISTICAS_ESTADO1_OFFSET
	jmp .inc_estado

	.estado_2:
	mov r9, ESTADISTICAS_ESTADO2_OFFSET
	
	.inc_estado:
	inc BYTE [r14 + r9]

	.inc_loop:
	add rbx, CASO_SIZE
	dec r12d
	jnz .loop

	pop r15
	pop r14
	pop r13
	pop r12
	pop rbx
	add rsp, 8
	pop rbp
	ret
