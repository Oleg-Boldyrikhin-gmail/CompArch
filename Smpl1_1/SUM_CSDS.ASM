;sum_csds.asm
;нахождение суммы двух слов, находящихся в сегменте данных в качестве переменных
data	segment
	a dw 01h
	b dw 02h
	s dw ?
data	ends
code	segment
	assume ds:data
begin:	mov dx, data
	mov ds, dx
	mov ax, a
	add ax, b
	mov s, ax
	mov ax, 4c00h
	int 21h
code	ends
	end begin