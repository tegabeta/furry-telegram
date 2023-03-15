.syntax unified
.thumb

.global task_d_test

.data

#include "exercise_3_defines.s"

.equ BAUD_VAL,0x1F40			@ Manually calculated value to set baud rate of 1000

.align
tx_str: .asciz "whatWHAT"
tx_len: .byte 8

.text

task_d_test:					@ Test file tx on UART4. Tested by connecting to task_d
	BL setup					@ and then task_d to task_b which rx on UART5
	B tx_loop

setup:							@ Setup PC10 for UART4 rx
	@ Set GPIO alternative functions
	LDR R0, =GPIOC
	MOV R1, 0x05				@ Create mask for alternate function (1010)
	STRB R1, [R0, AFRH + 1]		@ Store mask to bits 8-11 (PC10)

	@ Enable GPIO clocks
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	peripheral clock enable register
	MOV R2, 1 << IOPCEN			@ Create mask to enable GPIOC (bit 19)
	ORR R1, R2					@ Apply mask to stored value
	STR R1, [R0, #AHBENR]		@ Store masked value into register

	@ Enable GPIO port high speeds
	LDR R0, =GPIOC
	LDR R1, =0x00300000			@ Create mask for high speed on PC12
	STR R1, [R0, OSPEEDR]		@ Store mask to bits 20-11 (PC10)

	@ Enable peripheral clock register for UART
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART4_EN		@ Apply the bitmask for UART4 enable (bit 19)
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set alternative function mode
	LDR R0, =GPIOC
	LDR R1, =0x00200000			@ Mask for PC10 alternate function mode (10)
	STR R1, [R0, MODER]			@ Store mask to mode register

	@ Set Baud rate
	LDR R0, =UART4
	LDR R1, =BAUD_VAL			@ Load manually calculated value
	STRH R1, [R0, #USART_BRR] 	@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1, [R0, #USART_CR1] 	@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE @ Apply bitmask for enable bits listed to stored value
	STR R1, [R0, #USART_CR1] 	@ Store masked value back in control register 1

	BX LR

tx_loop:
	LDR R3, =tx_str				@ Load pointer to first char in string
	LDR R4, =tx_len				@ Load pointer to string length
	LDR R4, [R4]				@ Load value of string length
	BL transmit					@ Transmit string
	BL delay					@ Pause before repeating message (to accomplish 1000 Hz)

	B tx_loop					@ Restart tranmitting

transmit:
	LDR R1, [R0, USART_ISR] 	@ Load current UART interrupt status
	ANDS R1, 1 << UART_TXE 		@ Bitmask byte ready flag bit
	BEQ transmit 				@ Wait until byte ready to read flag raised

	LDRB R5, [R3], #1			@ Load next byte of string and increment pointer
	STRB R5,[R0, USART_TDR]		@ Store byte in transmit data register
	SUBS R4, #1					@ Decrement transmission length (remaining)

	BGT transmit				@ If transmission length >0, transmit next character

	LDRB R5, =0x00				@ If not, message transmitted now send null. Load null terminator
	STRB R5, [R0, USART_TDR]	@ Store byte in transmit data register

	BX LR 						@ Return to tranmission loop

delay:
	LDR R6, =0x1F40				@ Set delay counter (8000)

delay_loop:
	SUBS R6,#1					@ Decrement delay counter
	BGT delay_loop				@ While delay counter >0, go to decrement
	BX LR 						@ Else, return
