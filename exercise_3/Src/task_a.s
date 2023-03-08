.syntax unified
.thumb

.global task_a

.data

.equ RCC,		0x40021000		@ Resetting and clocks control register base address
.equ AHBENR,	0x14			@ Port clock enable register offset
.equ APB1ENR,	0x1C			@ Enable peripheral clocks register offset

.equ GPIOC,		0x48000800		@ GPIO port E register base address
.equ MODER,		0x00			@ GPIO port mode register offset
.equ OSPEEDR,	0x08			@ GPIO output speed register offset
.equ ODR,		0x14			@ GPIO port output data register offset
.equ AFRH,		0x24			@ GPIO alternative function high register offset

.equ USART,		0x40004C00		@
.equ CR1,		0x00			@ Control register 1 offset
.equ BRR,		0x0C			@ Baud rate register offset
.equ ISR,		0x1C 			@ Input status register offset
.equ TDR, 		0x28			@ Transmit data register offset
.equ UART_UE,	0				@ Enable bit for the entire UART
.equ UART_RE,	2				@ Enable bit for receiving
.equ UART_TE,	3				@ Enable bit for transmitting

.equ BAUD_VAL,0x1F40			@ Manually calculated value to set baud rate of 1000

.align
tx_str: .asciz "whatWHAT"
tx_len: .byte 8

.text

@1. Set alternative function - GPIOx, AFRH (0x24) to 0101
@2. Enable GPIO port clock - RCC (0x40021000), AHEBNR (0x14), bit 17/18/…/21 to 1
@3. Enable GPIO port high speed - GPIOx, OSPEEDR (0x08) to 11
@4. Enable peripheral clock register - RCC (0x40021000), APB1ENR (0x1C), bit 19, to 1
@5. Set pin to alternative function mode - GPIOx, MODER (0x00) to 10
@6. Set Baud rate - USART (0x40004C00), BRR (0x0c) to:
@7. Set USART control register 1 (CR1) - USART (0x40004C00), CR1 (0x00), bits 15-0:
@8. Enable transmit and receive -  USART (0x40004C00), CR1 (0x00), bits 2 and 3 to 1
@9. Enable USART - USART (0x40004C00), CR1 (0x00), bit 0 to 1

task_a :
	BL setup
	BL spam

setup :
	@ Set GPIOC alternative function
	LDR R0,=GPIOC
	MOV R1,0x55				@ Create mask for alternate function (1010)
	STRB R1,[R0,AFRH + 1]	@ Store mask to bits 20-23 (PC10-11)

	@ Enable GPIOC clock
	LDR R0,=RCC
	LDR R1,[R0,#AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2,1<<19			@ Create mask to enable GPIOE (bit 21)
	ORR R1,R2				@ Apply mask to stored GPIOE_ABHENR value
	STR R1,[R0,#AHBENR]		@ Store masked value into GPIOE_ABHENR

	@ Enable GPIO port high speed
	LDR R0,=GPIOC
	LDR R1,=0x00F00000 		@ Create mask for high speed on bits (1111)
	STR R1,[R0,OSPEEDR]		@ Store mask to bits 20-23 (PC10-11)

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 	@ Load the original value from register
	ORR R1, 1 << 19  		@ Apply the bitmask to bit 19 (UART4EN enable)
	STR R1, [R0, #APB1ENR] 	@ Store masked value into enable peripheral clocks register

	@ Set PC10-11 to alternative function mode (10)
	LDR R0,=GPIOC
	LDR R1,=0x00A00000		@ Mask for pins PC10 and PC11 alternate function mode
	STR R1,[R0,MODER]		@ Store mask to mode register

	@ Set Baud rate
	LDR R0,=USART			@ Set base address of the "UART4 setup" register
	LDR R1,=BAUD_VAL		@ Load manually calculated value
	STRH R1,[R0,#BRR] 		@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R0,=USART
	LDR R1,[R0,#CR1] 		@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE @ Apply bitmask for enable bits listed to stored value
	STR R1,[R0,#CR1] 		@ Store masked value back in control register 1

	BX LR

transmit:
	LDR R3,=tx_str
	LDR R4,=tx_len
	LDR R4,[R4]

tx_uart:

	LDR R1, [R0, USART_ISR] @ load the status of the UART4
	ANDS R1, 1 << UART_TXE @ 'AND' the current status with the bit mask that we are interested in
							  @ NOTE, the ANDS is used so that if the result is '0' the z register flag is set

	BEQ tx_uart @ loop back to check status again if the flag indicates there is no byte waiting

	LDRB R5,[R3],#1

	STRB R5, [R0, USART_TDR]

	SUBS R4, #1
	BGT tx_uart

	BL delay_loop

	B tx_loop


delay_loop:
	LDR R9, =0xfffff

delay_inner:

	SUBS R9, #1
	BGT delay_inner
	BX LR @ return from function call

transmit :

