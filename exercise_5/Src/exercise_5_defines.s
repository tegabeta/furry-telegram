.equ RCC,			0x40021000		@ Resetting and clocks control register base address
.equ AHBENR,		0x14			@ Port clock enable register offset
.equ APB1ENR,		0x1C			@ Enable peripheral clocks register offset
.equ IOPAEN,		17				@ IO port A enable bit
.equ IOPCEN, 		19				@ IO port C enable bit
.equ IOPDEN, 		20				@ IO port D enable bit
.equ IOPEEN,		21				@ IO port E enable bit
.equ UART4_EN, 		19				@ APB1ENR UART4 enable bit
.equ UART5_EN, 		20				@ APB1ENR UART5 enable bit

.equ GPIOA,			0x48000000		@ GPIO port A register base address
.equ GPIOC,			0x48000800		@ GPIO port E register base address
.equ GPIOD,			0x48000C00		@ GPIO port E register base address
.equ GPIOE,			0x48001000		@ GPIO port E register base address
.equ MODER,			0x00			@ GPIO port mode register offset
.equ OSPEEDR,		0x08			@ GPIO output speed register offset
.equ IDR,			0x10			@ GPIO port input data register offset
.equ ODR,			0x14			@ GPIO port output data register offset
.equ AFRL,			0x20			@ GPIO alternative function high register offset
.equ AFRH,			0x24			@ GPIO alternative function high register offset

.equ UART4,			0x40004C00		@ UART4 peripheral register base address
.equ UART5,			0x40005000 		@ UART5 peripheral register base address
.equ USART_CR1,		0x00			@ Control register 1 offset
.equ USART_BRR,		0x0C			@ Baud rate register offset
.equ USART_RQR, 	0x18			@ Request register offset
.equ USART_ISR,		0x1C 			@ Input status register offset
.equ USART_ICR, 	0x20			@ Interrupt flag clear register offset
.equ USART_RDR, 	0x24			@ Receive data register offset
.equ USART_TDR, 	0x28			@ Transmit data register offset

.equ UART_UE,		0				@ Enable bit for the entire UART
.equ UART_RE,		2				@ Enable bit for receiving
.equ UART_TE,		3				@ Enable bit for transmitting
.equ UART_TXE,		7				@ Byte read for read flag bit
.equ UART_ORE, 		3 				@ Overrun flag bit
.equ UART_ORECF,	3 				@ Overrun error flag clear bit
.equ UART_FE, 		1 				@ Framing error flag bit
.equ UART_FECF, 	3 				@ Framing error flag clear bit
.equ UART_RXFRQ,	3				@ Receive data flush request flag bit
.equ UART_RXNE, 	5				@ Receiver buffer (read data register) not empty flag bit
.equ UART_CMIE,		14				@ Character match interrupt enable bit
.equ UART_CMF,		17				@ Character match flag bit
.equ UART_CMCF, 	17				@ Character match flag clear bit

.equ BAUD_VAL,		0x46			@ Manually calculated value to set baud rate of 8 kHz
