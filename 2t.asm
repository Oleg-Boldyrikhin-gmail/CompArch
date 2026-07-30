;две равноправные задачи, передают управление друг другу
;tasm /m *.asm
;tlink /x /3 *.obj

	.386p
CSeg16 segment use16
	assume CS:CSeg16, DS:CSeg32, SS:SSeg
;точка входа в программу, инициализация DS
start:	mov ax, 3
	int 10h
	mov dx, CSeg32
	mov ds, dx
;включается адресная линия A20
	in al, 92h
	or al, 2
	out 92h, al
;рассчитываются и заполняются поля базы дескрипторов сегментов
	xor eax, eax
 	mov ax, cs
	shl eax, 4
	mov word ptr CS16Dsc+2, ax
	shr eax, 16
	mov byte ptr CS16Dsc+4, al
	mov ax, SSeg
	shl eax, 4
	mov word ptr SSegDsc+2, ax
	shr eax, 16
	mov byte ptr SSegDsc+4, al
	mov ax, CSeg32
	shl eax, 4
	mov edx, eax
	mov word ptr CS32Dsc+2, ax
	mov word ptr DS32Dsc+2, ax
	shr eax, 16
	mov byte ptr CS32Dsc+4, al
	mov byte ptr DS32Dsc+4, al
	mov eax, edx
	add eax, offset TSS1
	mov word ptr TSS1Dsc+2, ax
	shr eax,16
	mov byte ptr TSS1Dsc+4, al
	mov eax, edx
	add eax, offset TSS2
	mov word ptr TSS2Dsc+2,ax
	shr eax,16
	mov byte ptr TSS2Dsc+4,al

;рассчитывается линейный адрес начала GDT (база GDT), заполняется соответствующее поле переменной gdtr
	mov eax, edx
	add eax, offset GDT
	mov dword ptr gdtr+2, eax
;загружается регистр GDTR значением одноименной переменной
	lgdt fword ptr gdtr
;запрещаются маскируемые прерывания
	cli
;устанавливается бит PE
	mov eax, cr0
	or al, 1
	mov cr0, eax
;JMP в код защищенного режима
	db 66h
	db 0EAh
	dd offset PMentry
	dw CS32Sel
;точка возврата из кода защищенного режима, сбрасывается бит PE
RMret: mov eax, cr0
	and al, 0FEh
	mov cr0, eax
	db 0EAh
	dw $+4
	dw CSeg16
;настроить сегментные регистры для реального режима
	mov ax,CSeg32
	mov ds,ax
	mov ax,0B800h
	mov es,ax
	mov ax,Sseg
	mov ss,ax
	mov sp,stack1_l
;разрешаются маскируемые прерывания
	sti
;завершение работы программы
 	mov ah, 4Ch
	int 21h
CSeg16 ends
;сегмент кода защищенного режима
CSeg32 segment use32
	assume cs:CSeg32
;Глобальная таблица дескрипторов
GDT	label byte
	db 8 dup(0)					;дескриптор 0
CS16Dsc db 0FFh,0FFh,0,0,0,10011010b,0,0		;дескриптор 1
CS32Dsc db 0FFh,0FFh,0,0,0,10011010b,11001111b,0	;дескриптор 2
DS32Dsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0	;дескриптор 3
VSegDsc db 0FFh,0FFh,0,80h,0Bh,10010010b,11001111b,0	;дескриптор 4 (Video)
SSegDsc db 0FFh,0FFh,0,0,0,10010010b,11001111b,0        ;дескриптор 5 (Стек)
TSS1Dsc db 067h,0,0,0,0,10001001b,01000000b,0	;дескриптор TSS задачи 1
TSS2Dsc db 067h,0,0,0,0,10001001b,01000000b,0	;дескриптор TSS задачи 2
	GDT_l = $-GDT				;длина GDT
;переменная, значение которой загружается в GDTR
gdtr	dw GDT_l-1				;лимит GDT
	dd ?					;база GDT

CS16Sel equ 0000000000001000b			;селектор дескриптора 1
CS32Sel equ 0000000000010000b			;селектор дескриптора 2
DS32Sel equ 0000000000011000b			;селектор дескриптора 3
VSegSel equ 0000000000100000b			;селектор дескриптора 4
SSegSel equ 0000000000101000b			;селектор дескриптора 5
TSS1Sel equ 0000000000110000b			;селектор дескриптора 6
TSS2Sel equ 0000000000111000b			;селектор дескриптора 7

TSS1 db 68h dup(0)
TSS2 dd 0,0,0,0,0,0,0,0				;PrevTaskLink, стеки, CR3
	dd offset task2				;EIP
	dd 0,0,0,0,0,stack2_l,0,0,0A0h		;EFLAGS и GPRs
	dd VSegSel,CS32Sel,SSegSel,DS32Sel,0,0	;сегментные регистры
	dd 0					;LDTR
	dd 0					;флаги задачи и адрес таблицы ввода-вывода

;сообщения, выводимые задачами
msg1	db 'T',7,'a',7,'s',7,'k',7,'1',7,' ',7,'i',7,'s',7,' ',7
	db 'r',7,'u',7,'n',7,'n',7,'i',7,'n',7,'g',7
	msg1_l = $-msg1
msg2	db 'T',7,'a',7,'s',7,'k',7,'2',7,' ',7,'i',7,'s',7,' ',7
	db 'r',7,'u',7,'n',7,'n',7,'i',7,'n',7,'g',7
	msg2_l = $-msg2

;точка входа в код защищенного режима
PMentry:
;инициализация сегментных регистров
	mov ax, DS32Sel
	mov ds, ax
	mov ax, VSegSel
	mov es, ax
	mov ax, SSegSel
	mov ss, ax
	mov esp, stack1_l
	xor edi, edi
	xor ebx, ebx
;загрузить TSS1Sel в регистр TR
	mov ax, TSS1Sel
	ltr ax
task1:
;инициализация указателя на сообщение
	mov esi, offset msg1
;инициализация счетчика длиной сообщения
	mov ecx, msg1_l
;вывод сообщения
	rep movsb
;переключение на задачу 2
	db 0EAh
	dd 0
	dw TSS2Sel
	add edi, 140h-msg1_l
	inc bl
	cmp bl, 8
	jb task1

;возвpат в реальный режим
	db 0EAh
	dd offset RMret
	dw CS16Sel

;задача 2
task2:
;инициализация указателя на сообщение
	mov esi, offset msg2
;инициализация счетчика длиной сообщения
	mov ecx, msg2_l
;вывод сообщения
	rep movsb
	add edi, 140h-msg2_l
;переключение на задачу 1
	db 0EAh
	dd 0
	dw TSS1Sel
	jmp task2
CSeg32 ends
;сегмент стека
SSeg segment stack use16
	stack1 db 100h dup(?)			;стек задачи 1
	stack1_l = $-stack1
	stack2 db 100h dup(?)			;стек задачи 2
	stack2_l = $-stack1
SSeg ends
	end start
