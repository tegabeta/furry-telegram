.syntax unified
.thumb

.global task_d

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

.align
tx_buffer: .space 64 			@ Initialise buffer ??Why this size
tx_buffer_size: .byte 63		@ Set buffer size (space-1, leaving room for null char)

.text

@1. Set alternative function - GPIOx, AFRH (0x24) to 0101
@2. Enable GPIO port clock - RCC (0x40021000), AHEBNR (0x14), bit 17/18/…/21 to 1
@3. Enable GPIO port high speed - GPIOx, OSPEEDR (0x08) to 11
@4. Enable peripheral clock register - RCC (0x40021000), APB1ENR (0x1C), bit 19, to 1
@5. Set pin to alternative function mode - GPIOx, MODER (0x00) to 10
@6. Set Baud rate - USART (0x40004C00), USART_BRR (0x0c) to:
@7. Set USART control register 1 (USART_CR1) - USART (0x40004C00), USART_CR1 (0x00), bits 15-0:
@8. Enable transmit and receive -  USART (0x40004C00), USART_CR1 (0x00), bits 2 and 3 to 1
@9. Enable USART - USART (0x40004C00), USART_CR1 (0x00), bit 0 to 1

task_d:
	BL setup_uart4_rx
	BL setup_uart5_tx
	B forwarding_loop

setup_uart4_rx:					@ PC11
	@ Set GPIOC alternative function
	LDR R0, =GPIOC
	MOV R1, 0x5					@ Create mask for alternate function (1010)
	STRB R1, [R0, AFRH + 1]		@ Store mask to bits 20-23 (PC10-11)

	@ Enable GPIOC clock
	LDR R0,= RCC
	LDR R1, [R0, #AHBENR]		@ Load current value of	peripheral clock enable register
	MOV R2, 1 << IOPCEN			@ Create mask to enable GPIOC (bit 19)
	ORR R1, R2					@ Apply mask to stored value
	STR R1, [R0, #AHBENR]		@ Store masked value back into register

	@ Enable GPIO port high speed
	LDR R0, =GPIOC
	LDR R1, =0x00C00000 		@ Create mask for high speed on bits 22-23 for PC11
	STR R1, [R0, OSPEEDR]		@ Store mask to output speed register

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART4_EN  		@ Apply the bitmask to bit 19 (UART4 enable)
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC10-11 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x00800000			@ Mask for pins PC10 and PC11 alternate function mode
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

setup_uart5_tx:					@ PC12
	@ Set GPIOC alternative function
	MOV R1, 0x05				@ Create mask for alternate function (1010)
	LDR R0, =GPIOC
	STRB R1, [R0, AFRH + 2]		@ Store mask to bits 24-25 (PC12)

	@ Enable GPIOC clock
	LDR R0, =RCC
	LDR R1, [R0,#AHBENR]		@ Load current value of	peripheral clock enable register
	MOV R2, 1 << IOPCEN			@ Create mask to enable GPIOC (bit 19)
	ORR R1, R2					@ Apply mask to stored  value
	STR R1, [R0,#AHBENR]		@ Store masked value into register

	@ Enable GPIOC port high speeds
	LDR R1, =0x03000000			@ Create mask for high speed on PC12
	LDR R0, =GPIOC
	STR R1, [R0,OSPEEDR]		@ Store mask to bits 24-25 (PC12: UART5_TX)

	@ Enable peripheral clock register
	LDR R0, =RCC
	LDR R1, [R0, #APB1ENR] 		@ Load the original value from register
	ORR R1, 1 << UART5_EN		@ Apply the bitmask to bit 20 (UART5EN enable)
	STR R1, [R0, #APB1ENR] 		@ Store masked value into enable peripheral clocks register

	@ Set PC12 and PD2 to alternative function mode (10)
	LDR R0, =GPIOC
	LDR R1, =0x02000000			@ Mask for PC12 alternate function mode
	STR R1, [R0,MODER]			@ Store mask to mode register

	@ Set Baud rate
	LDR R0, =UART5				@ Set base address of the "UART5 setup" register
	LDR R1, =BAUD_VAL			@ Load manually calculated value
	STRH R1, [R0, #USART_BRR] 	@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1, [R0, #USART_CR1] 	@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE 	@ Apply bitmask for enable bits listed to stored value
	ORR R1, 1 << UART_CMIE 	@ Apply bitmask for enable bits listed to stored value
	STR R1, [R0, #USART_CR1] 	@ Store masked value back in control register 1

	BX LR

forwarding_loop:
	LDR R6, =rx_buffer			@ Load pointer to buffer
	LDR R7, =rx_buffer_size		@ Load pointer to buffer size
	LDRB R7, [R7]				@ Load value of buffer size
	MOV R8, #0x00				@ Initialise buffer position value

	BL rx						@ Recieve message
	BL tx						@ Transmit message
	B forwarding_loop

rx:
	LDR R0, =UART4

	LDR R1, [R0, USART_ISR] 	@ Load current UART5 interrupt status
	TST R1, 1 << UART_RXNE 		@ Check a new byte is ready to be read
	BEQ rx 						@ If no new byte is avaliable, restart loop - dont continue

	LDR R1, [R0, USART_ISR] 	@ Load UART interrupt status
	TST R1, 1 << UART_ORE | 1 << UART_FE	@ Test for frame error or overrun error
	BNE clear_errors			@ If either error triggered, go to clear

	LDRB R3, [R0, USART_RDR]	@ Load the lowest byte from read data register

	STRB R3, [R6, R8] 			@ Store the read value into the next unused byte
	ADD R8, #1					@ Increment to update where next read is stored

	LDR R1, [R0, USART_ISR] 	@ Load UART interrupt status
	TST R5, 1 << UART_CMF		@ Test for character match flag (null char)
	BX LR						@ End if null char matched

	CMP R7, R8					@ Check if buffer position has reached end of buffer
	BGT get_next_byte			@ If not, retrieve next byte

	LDRB R3, =0x00				@ If yes, load null char
	STRB R3, [R6, R8] 			@ Store null char to end of buffer
	BX LR						@ Terminate rx

clear_errors:
	LDR R1, [R0, USART_ICR] 	@ Load current interrupt and clear status
	ORR R1, 1 << UART_ORECF | 1 << UART_FECF	@ Mask current value with overrun and frame error clear flags
	STR R1, [R0, USART_ICR] 	@ Store masked value to enact change

	B rx						@ Return to wait on byte

get_next_byte:
	LDR R1, [R0, USART_RQR] 	@ Load current request register values
	ORR R1, 1 << UART_RXFRQ		@ Mask read data flush request bit; confirm new byte ready to read
	STR R1, [R0, USART_RQR]		@ Store masked request register value to enact change

	BGT rx						@ Why GT?

tx:
	LDR R1, =UART5

	LDR R1, [R0, USART_ISR] 	@ Load current UART5 interrupt status
	ANDS R1, 1 << UART_TXE 		@ Bitmask byte ready flag bit
	BEQ tx 						@ Wait until byte ready to read flag raised

	LDRB R3, [R6], #1			@ Load next byte of string and increment pointer
	STRB R3, [R1, USART_TDR]	@ Store byte in transmit data register

	CMP R3, #0x00				@ Null reached, therefore message finished
	BEQ forwarding_loop			@ Terminate rx, return and listen for next message

	B tx						@ If not null, transmit next char
