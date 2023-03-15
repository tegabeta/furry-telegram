.syntax unified
.thumb

.global task_d_test

.data

.equ RCC,		0x40021000		@ Resetting and clocks control register base address
.equ AHBENR,	0x14			@ Port clock enable register offset
.equ APB1ENR,	0x1C			@ Enable peripheral clocks register offset
.equ IOPCEN, 	19				@ IO port C enable bit
.equ IOPDEN, 	20				@ IO port D enable bit
.equ UART4_EN, 	19				@ APB1ENR UART4 enable bit
.equ UART5_EN, 	20				@ APB1ENR UART5 enable bit

.equ GPIOC,		0x48000800		@ GPIO port E register base address
.equ GPIOD,		0x48000C00		@ GPIO port E register base address
.equ MODER,		0x00			@ GPIO port mode register offset
.equ OSPEEDR,	0x08			@ GPIO output speed register offset
.equ ODR,		0x14			@ GPIO port output data register offset
.equ AFRL,		0x20			@ GPIO alternative function high register offset
.equ AFRH,		0x24			@ GPIO alternative function high register offset

.equ UART4,		0x40004C00		@ UART4 peripheral register base address
.equ UART5,		0x40005000 		@ UART5 peripheral register base address
.equ USART_CR1,	0x00			@ Control register 1 offset
.equ USART_BRR,	0x0C			@ Baud rate register offset
.equ USART_RQR, 0x18			@ Request register offset
.equ USART_ISR,	0x1C 			@ Input status register offset
.equ USART_ICR, 0x20			@ Interrupt flag clear register offset
.equ USART_RDR, 0x24			@ Receive data register offset
.equ USART_TDR, 0x28			@ Transmit data register offset

.equ UART_UE,	0				@ Enable bit for the entire UART
.equ UART_RE,	2				@ Enable bit for receiving
.equ UART_TE,	3				@ Enable bit for transmitting
.equ UART_TXE,	7				@ Byte read for read flag bit
.equ UART_ORE, 	3 				@ Overrun flag bit
.equ UART_ORECF,3 				@ Overrun error flag clear bit
.equ UART_FE, 	1 				@ Framing error flag bit
.equ UART_FECF, 3 				@ Framing error flag clear bit
.equ UART_RXFRQ,3				@ Receive data flush request flag bit
.equ UART_RXNE, 5				@ Receiver buffer (read data register) not empty flag bit
.equ UART_CMIE,	14				@ Character match interrupt enable bit
.equ UART_CMF,	17				@ Character match flag bit
.equ UART_CMCF, 17				@ Character match flag clear bit

.equ BAUD_VAL,0x1F40			@ Manually calculated value to set baud rate of 1000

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
