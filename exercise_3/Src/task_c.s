.syntax unified
.thumb

.global task_c

.data

.equ RCC,		0x40021000		@ Resetting and clocks control register base address
.equ AHBENR,	0x14			@ Port clock enable register offset
.equ APB1ENR,	0x1C			@ Enable peripheral clocks register offset
.equ UART5_EN, 	20

.equ GPIOC,		0x48000800		@ GPIO port E register base address
.equ GPIOD,		0x48000C00		@ GPIO port E register base address
.equ MODER,		0x00			@ GPIO port mode register offset
.equ OSPEEDR,	0x08			@ GPIO output speed register offset
.equ ODR,		0x14			@ GPIO port output data register offset
.equ AFRL,		0x20			@ GPIO alternative function high register offset
.equ AFRH,		0x24			@ GPIO alternative function high register offset

.equ UART5,		0x40005000 		@ UART5 peripheral register base address
.equ CR1,		0x00			@ Control register 1 offset
.equ USART_CR2,	0x04			@ Control register 2 offset
.equ BRR,		0x0C			@ Baud rate register offset
.equ ISR,		0x1C 			@ Input status register offset
.equ TDR, 		0x28			@ Transmit data register offset
.equ UART_UE,	0				@ Enable bit for the entire UART
.equ UART_RE,	2				@ Enable bit for receiving
.equ UART_TE,	3				@ Enable bit for transmitting
.equ UART_TXE,	7				@ Byte read for read flag bit
.equ USART_CMIE,14				@ Character match interrupt enable bit
.equ USART_CMF,	17				@ Character match flag bit
.equ USART_CMCF,17				@ Character match flag clear bit

.equ BAUD_VAL,0x1F40			@ Manually calculated value to set baud rate of 1000

.align
tx_str: .asciz 0x48656C6C6F20776F726C6421 @ Hex encoding of ASCII: "Hello world\0"
tx_len: .byte 13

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

task_c :
	BL setup
	BL tx_loop


setup :
	@ Set GPIO alternative functions
	MOV R1,0x05				@ Create mask for alternate function (1010)
	LDR R0,=GPIOC
	STRB R1,[R0,AFRH + 2]	@ Store mask to bits 24-25 (PC12)
	LDR R0,=GPIOD
	STRB R1,[R0,AFRL + 1]	@ Store mask to bits 4-5 (PD2)

	@ Enable GPIO clocks
	LDR R0,=RCC
	LDR R1,[R0,#AHBENR]		@ Load current value of	GPIOD_ABHENR
	MOV R2,1<<19|1<<20		@ Create mask to enable GPIOC and GPIOD (bits 19-20)
	ORR R1,R2				@ Apply mask to stored GPIOD_ABHENR value
	STR R1,[R0,#AHBENR]		@ Store masked value into GPIOD_ABHENR

	@ Enable GPIO port high speeds
	LDR R1,=0x03000000		@ Create mask for high speed on PC12
	LDR R0,=GPIOC
	STR R1,[R0,OSPEEDR]		@ Store mask to bits 24-25 (PC12: UART5_TX)
	LDR R1,=0x00000300		@ Create mask for high speed on PD2
	LDR R0,=GPIOD
	STR R1,[R0,OSPEEDR]		@ Store mask to bits 4-5 (PD2: UART5_RX)

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 	@ Load the original value from register
	ORR R1, 1 << UART5_EN	@ Apply the bitmask to bit 19 (UART4EN enable)
	STR R1, [R0, #APB1ENR] 	@ Store masked value into enable peripheral clocks register

	@ Set PC12 and PD2 to alternative function mode (10)
	LDR R0,=GPIOC
	LDR R1,=0x02000000		@ Mask for PC12 alternate function mode
	STR R1,[R0,MODER]		@ Store mask to mode register
	LDR R0,=GPIOD
	LDR R1,=0x00000020		@ Mask for PD2 alternate function mode
	STR R1,[R0,MODER]		@ Store mask to mode register

	@ Set Baud rate
	LDR R0,=UART5			@ Set base address of the "UART4 setup" register
	LDR R1,=BAUD_VAL		@ Load manually calculated value
	STRH R1,[R0,#BRR] 		@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1,[R0,#CR1] 		@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << USART_CMIE | 1 << UART_UE @ Apply bitmask for enable bits listed to stored value
	STR R1,[R0,#CR1] 		@ Store masked value back in control register 1

	BX LR

tx_loop:
	LDR R3,=tx_str			@ Load pointer to first char in string
	LDR R4,=tx_len			@ Load pointer to string length
	LDR R4,[R4]				@ Load value of string length
	BL transmit				@ Transmit string
	BL delay				@ Pause before repeating message (to accomplish 1000 Hz)

	B tx_loop				@ Restart tranmitting

transmit:
	LDR R1,[R0,ISR] 		@ Load current UART5 interrupt status
	ANDS R1,1 << UART_TXE 	@ Bitmask byte ready flag bit
	BEQ transmit 			@ Wait until byte ready to read flag raised

	LDRB R5,[R3],#1			@ Load next byte of string and increment pointer

	LDR R1, [R0, USART_ISR] @ Load the status of the UART4
	TST R5, 1 << USART_CMF	@ Test for character match flag (null char)
	BNE stop_tx				@ End if null char matched

	STRB R5,[R0,TDR]		@ Otherwise, store byte in transmit data register
	SUBS R4, #1				@ Decrement transmission length (remaining)

	BGT transmit			@ If transmission length >0, transmit next character
	BX LR 					@ Else, return to main loop

delay:
	LDR R6, =0x1F40			@ Set delay counter (8000)

delay_loop:
	SUBS R6,#1				@ Decrement delay counter
	BGT delay_loop			@ While delay counter >0, go to decrement
	BX LR 					@ Else, return

stop_tx:
