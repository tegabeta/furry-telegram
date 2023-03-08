.syntax unified
.thumb

.global task_b

.data

.equ RCC,0x40021000			@ Resetting and clocks control register base address
.equ AHBENR,0x14			@ Port clock enable register offset
.equ APB1ENR,0x1C			@ Enable peripheral clocks register offset
.equ UART5_EN, 	20

.equ GPIOC,0x48000800		@ GPIO port E register base address
.equ GPIOD,0x48000C00		@ GPIO port E register base address
.equ MODER,0x00				@ GPIO port mode register offset
.equ OSPEEDR,0x08			@ GPIO output speed register offset
.equ ODR,0x14				@ GPIO port output data register offset
.equ AFRH,0x24				@ GPIO alternative function high register offset
.equ AFRL,0x20				@ GPIO alternative function high register offset

.equ UART5,0x40005000 		@ UART5 peripheral register base address
.equ USART,0x40004C00		@
.equ USART_ISR, 0x1C		@ UART status regster offset
.equ UART_RXNE, 5
.equ USART_ICR, 0x20
.equ USART_RDR, 0x24
.equ USART_RQR, 0x18
.equ UART_ORE, 3 			@ Overrun flag
.equ UART_FE, 1 			@ Frame error
.equ UART_ORECF, 3 			@ Overrun clear flag
.equ UART_FECF, 3 			@ Frame error clear flag
.equ UART_RXFRQ, 3

.equ CR1,0x00				@ Control register 1 offset
.equ BRR,0x0c				@ Baud rate register offset
.equ UART_UE, 0				@ Enable bit for the entire UART
.equ UART_RE, 2				@ Enable bit for receiving
.equ UART_TE, 3				@ Enable bit for transmitting

.equ BAUD_VAL,8000



.align

incoming_buffer: .space 62 	@Initialise space
incoming_counter: .byte 62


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

task_b :
	BL setup

	LDR R6, =incoming_buffer
	LDR R7, =incoming_counter
	LDRB R7, [R7]
	MOV R8, #0x00

	B loop_forever

loop_forever:

	LDR R0, =USART 			@ the base address for the register to set up UART5

	TST R1, 1 << UART_RXNE 	@ Check a new byte is ready to be read
	BEQ loop_forever 		@ If no new byte is avaliable, restart loop - dont continue


	LDR R1, [R0, USART_ISR] @ load the status of the UART4
	TST R1, 1 << UART_ORE | 1 << UART_FE
							@ Test for frame error or overrun error
	BNE error_correct


	LDRB R3, [R0, USART_RDR]@ load the lowest byte
	STRB R3, [R6, R8] 		@ Store the read value into the next unused byte
	ADD R8, #1				@ Increment to update where next read is stored

	CMP R7, R8				@Check if counter has reached end
	BGT continue
	MOV R8, #0				@If counter has reached end, reset it to 0


error_correct:

	LDR R1, [R0, USART_ICR] @ load the status of the error flags
	ORR R1, 1 << UART_ORECF | 1 << UART_FECF
							@ Clear the overrun and/or frame error flags
	STR R1, [R0, USART_ICR] @ load the status of the error flags again, confirming change
	B loop_forever


continue:

	LDR R1, [R0, USART_RQR] @ load the recieve status
	ORR R1, 1 << UART_RXFRQ	@ Confirm new byte ready to read
	STR R1, [R0, USART_RQR]	@ load recieve status again and confirm change

	BGT loop_forever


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
	LDR R0,=UART5			@ Set base address of the "UART5 setup" register
	LDR R1,=BAUD_VAL		@ Load manually calculated value
	STRH R1,[R0,#BRR] 		@ Store value in low half-word

	@ Set USART control register 1 enable bits
	LDR R1,[R0,#CR1] 		@ Load current value from the control register 1
	ORR R1, 1 << UART_TE | 1 << UART_RE | 1 << UART_UE @ Apply bitmask for enable bits listed to stored value
	STR R1,[R0,#CR1] 		@ Store masked value back in control register 1

	BX LR
