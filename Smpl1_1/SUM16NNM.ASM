;sum16nnm.asm
;нахождение суммы двух слов без использования имен переменных
indat	segment
	dw 01h
	dw 02h
indat	ends
outdat	segment
	dw ?
outdat	ends
code	segment
begin:	mov dx, indat
	mov ds, dx
	mov dx, outdat
	mov es, dx
	mov ax, ds:0000
	add ax, ds:0002
	mov es:0000, ax
	mov ax, 4c00h
	int 21h
code	ends
	end begin