;sum_cs.asm
;нахождение суммы двух слов, находящихся в сегменте кода в самих командах
code	segment
begin:	mov ax, 01h
	add ax, 02h
	mov ax, 4c00h
	int 21h
code	ends
	end begin