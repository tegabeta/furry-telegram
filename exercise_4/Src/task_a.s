.syntax unified
.thumb

.global task_a



.equ GPIOA, 0x48000000	  	@ base register for GPIOA (pa15 is the TIM2, CH1 output)
.equ GPIOx_AFRH, 0x24		@ offset for setting the alternate pin function




.data
@ define variables


.text
@ define text



task_a:


forever_loop:
	B forever_loop
