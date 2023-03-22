.syntax unified
.thumb

.global board_a

.data

#include "exercise_5_defines.s"

.align
tx_str: .asciz "Helo World!"
tx_len: .byte 12

.text

board_a:
	BL setup_UART
	BL setup_LEDS
	BL setup_BTTN

	LDR R2, =tx_str
	B tx_loop

setup_BTTN:
	@ Enable GPIOE clock
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2, 1 << IOPAEN			@ Create mask to enable GPIOE (bit 21)
	ORR R1, R2					@ Apply mask to stored GPIOE_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOE_ABHENR

	LDR R0, =GPIOA
	LDRB R1, [R0, #MODER]		@ Store current mode configuration
	AND R1, #0b11111100			@ Mask user button (PA0) bits (0-1) to input mode (00)
	STRB R1, [R0, #MODER]		@ Store in mode register

	BX LR

tx_loop:
	LDR R2, =tx_str				@ Load pointer to start of transmission string
	LDR R5, =tx_len				@ Load pointer to transmission length
	LDR R5, [R5]				@ Load value of transmission length
	@SUB R5, #1					@ To use MI branching condition

tx_byte:
	SUBS R5, #1					@ Decrement transmission length
	BMI tx_loop					@ If transmission length <0 reload string

	CMP R5, #0
	BNE not_null
	LDRB R3, =0x00
	B encode

not_null:
	LDRB R3, [R2]  				@ Load value pointed to by R2 into R3
	LDRB R4, [R2], #1			@ Load value pointed to by R2 into R4 then increment pointer

encode:
	@ Apply encoding, read from North counter clockwise
	LSR R4, #6					@ Move MSB to LSB position
	LSL R3, #2					@ Bit-shift left (set MSB to align with North on board)
	ORR R3, R4 					@ Set new LSB to original MSB (or vice versa); achieving wrap around of otherwise lost bit

	LDR R0, =GPIOE
	STRB R3, [R0, #ODR + 1] 	@ Store char to highbyte of GPIOE_ODR
	B wait_on_button			@ Wait for button press before loading next char

wait_on_button:
	BL transmit					@ Transmit repeatedly while waiting on button
	BL delay					@ Control transmit rate NEEDED?

	LDR R0, =GPIOA
	LDRB R4, [R0, #IDR] 		@ Load lowest byte from GPIOA_IDR
	ANDS R4, #0x01      		@ Bitmask bit 0 of GPIOA_IDR (byte 0 is user button)

	BNE tx_byte       			@ If pressed, first bit non-zero hence continue
	B wait_on_button			@ Otherwise continue waiting on button press

transmit:
	LDR R0, =UART5
	LDR R1, [R0, USART_ISR] 	@ Load current UART interrupt status
	ANDS R1, 1 << UART_TXE 		@ Bitmask byte ready flag bit
	BEQ transmit 				@ Wait until byte ready to read flag raised

	STRB R3, [R0, USART_TDR]	@ Store byte in transmit data register
	BX LR

delay:
	LDR R6, =0x5FFFF			@ Set delay counter (800 000 / 10Hz)

delay_loop:
	SUBS R6, #1					@ Decrement delay counter
	BGT delay_loop				@ While delay counter >0, go to decrement
	BX LR 						@ Else, return

setup_UART:
	@ Enable GPIO clocks
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOD_ABHENR
	MOV R2, 1 << IOPCEN | 1<< IOPDEN	@ Create mask to enable GPIOC and GPIOD (bits 19-20)
	ORR R1, R2					@ Apply mask to stored GPIOD_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOD_ABHENR

	@ Set GPIO alternative functions
	MOV R1, 0x5					@ Create mask for alternate function (1010)
	LDR R0, =GPIOC
	STRB R1, [R0, AFRH + 2]		@ Store mask to bits 24-25 (PC12)
	LDR R0, =GPIOD
	STRB R1, [R0, AFRL + 1]		@ Store mask to bits 4-5 (PD2)

	@ Enable GPIO port high speeds
	LDR R1, =0x03000000			@ Create mask for high speed on PC12
	LDR R0, =GPIOC
	STR R1, [R0, OSPEEDR]		@ Store mask to bits 24-25 (PC12: UART5_TX)
	LDR R1, =0x00000300			@ Create mask for high speed on PD2
	LDR R0, =GPIOD
	STR R1, [R0, OSPEEDR]		@ Store mask to bits 4-5 (PD2: UART5_RX)

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART5_EN		@ Apply the bitmask to UART enable bit
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC12 and PD2 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x02000000			@ Mask for PC12 alternate function mode
	STR R1, [R0, MODER]			@ Store mask to mode register
	LDR R0, =GPIOD
	LDR R1, =0x00000020			@ Mask for PD2 alternate function mode
	STR R1, [R0, MODER]			@ Store mask to mode register

	@ Set Baud rate
	LDR R0, =UART5				@ Set base address of the "UART5 setup" register
	LDR R1, =BAUD_VAL			@ Load manually calculated value
	STRH R1, [R0, #USART_BRR] 	@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1, [R0, #USART_CR1] 	@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE 	@ Apply bitmask for enable bits listed to stored value
	ORR R1, 1 << UART_CMIE 		@ Apply bitmask for enable bits listed to stored value
	STR R1, [R0, #USART_CR1] 	@ Store masked value back in control register 1

	BX LR

setup_LEDS:
	@ Enable GPIOE clock
	LDR R0, =RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2, 1 << IOPEEN			@ Create mask to enable GPIOE (bit 21)
	ORR R1, R2					@ Apply mask to stored GPIOE_ABHENR value
	STR R1, [R0, #AHBENR]		@ Store masked value into GPIOE_ABHENR

	@ Set PE8-15 to output mode (01)
	LDR R0, =GPIOE
	LDR R2, =0x5555 			@ Sequence for output mode on all 8 LEDs
	STRH R2, [R0, #MODER + 2] 	@ Store value in high-halfword (pins 8-15)

	BX LR
