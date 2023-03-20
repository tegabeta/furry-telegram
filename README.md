# furry-telegram
-
<br>

**furry-telegram • Group 4**

**Group Members:**

- Angus McLean • amcl3020
- Joshua Novick • jnov2494
- Leon Ortega • lort4112

<br>
<br>

**Exercise 1: Memory and pointers**
--

_Roles:_
- Angus McLean • Alphabetic Check • Task A
- Joshua Novick • Task B
- Leon Ortega • Task C

_Description:_

a common testing process of the input string is run for all three tasks in excercise one.
this testing process works by looping through each char in the input string and running multiple checks on it
these checks include ensuring the char is within the range of ascii letters in upper case and lower case. if not, 
the program will skip that char and continue to the next one. Additionally the program will check for the null 
terminator charachter, in which case the program will end as the end of the string has been met

<br>

*Task A*
 - after completing the checks, the program will perfrom a bitflip on the 3rd MSB by and'ing the char with 0b11011111
this set the charachter to uppercase if it is lowercase and have no change if it is already uppercase, completing the task

*Task B*
 - after completing the checks, the program will complete 5 more checks which check if the char is ascii uppercase A,E,I,O or U
if any of these conditions are met, the current char will be set to lower case in the same fashion as above
and the loop will continue to the next letter. if none of the vowel conditions are met and it has passed the previous
checks the char must be a constonant and is then made lower case.

*Task C*
- Task C again begins by running the checks on the string. after that it loops through each char in the string, checking for
a '.'. If one is passed, a capitalised flag is raised, and the char in the next iteration of the loop will be set to uppercase
using the same processas in task A.

<br>

*Testing processes*
- A premade plan for testing before the code is written is important to ensure that any edge cases are met, and the program
fully satisfys the design brief. The plan includes testcases of different inputs to each of the tasks that are abnormal,
ensuring the code can deal with all inputs. Examples of these testcases is inputting non-alphabetical strings, empty strings,
and long strings. In addition to this, further specific testcases were built for each task A,B and C to seperatly test their
functionality. The output of each of these programs was observed by setting a breakpoint right before the end of each program 
and using the memory viewer to view the edited strings. Viewing these strings allowed us to confirm functionality in the programs
and rectify any errors.
<br>
<br>

**Exercise 2: Digital I/O**
--

_Roles:_
- Angus McLean • base function coding
- Joshua Novick • code assistance
- Leon Ortega • debugging

_Description:_

- Excercise 2 used the digital I/O functionality of the board, using the button as input and LED's as output to complete various
different tasks. Each program must begin with the initialisation of the GPIOE clock and setting the LED pins to output mode so they 
can be used to display information
<br>

*Task A*
- Task A begins with the initialisation of the clock and LED pins, then the rotation direction and number of LED's to rotated are 
loaded in. After this, the 8 bit binary LED state int is created corresponding to whether each LED is on or off. Then bit shifts left or right
are used to change the LED state depending on whether the roation should be CW or CCW. Finally the shift_done function is called after 8 ticks
to confirm that the rotation works properly.

*Task B*
- Task B follows the same intialisation of the clock and LED pins as done in task A. Following this, After this, the binary reading CCW from N 
on the STM, the LEDs represent the ASCII encoding of the character in binary (achieved with left-bitshift with wrapping). This method ensures
every char will have a unique LED pattern.

*Task C*
- Task C follows a very similar method to task B although for this application, begining with the same initialisation, although the user input button is also
initiated by setting PA0 to input mode.The program then loops through a string which contains every letter in the alphabet, with the user input button
causing the loop to iterate. Additionally the program checks if it is at the end of the string on each iteration, if so it will recycle back to the begining.
<br>

*Testing Processes*
- Excercise 2 is quite simple to test as each task has a well defined outcome that can be viewed physically on the discovery board. Each program should be tested
for the case of incorrect inputs, such as non-alphabetical or null inputs. Additionally task C includes non-preprogammed input in the form of the user button.
Hence it should be tested one press of the button causes exactly one loop iteration by viewing affirming the LED ASCII code. Additionally it should be confirmed
that the program acts expectedly when the button is held, pressed rapidly or pressed very softly.
<br>
<br>

**Excercise 3: Serial communication**
--

_Roles:_
- Angus McLean • Setup and tx
- Joshua Novick • rx and testing
- Leon Ortega • debugging

_Description:_
-Excercise 3 uses UART5 on the discovery board to transmit a string of charachters from one device to another. In order for transmission, both boards must be initialised in the same fashion, with the same variables. The common initialisation process between both tx and rx devices is as follows.

1. Set alternative function - GPIOx, AFRH (0x24) to 0101
2. Enable GPIO port clock - RCC (0x40021000), AHEBNR (0x14), bit 17/18/…/21 to 1
3. Enable GPIO port high speed - GPIOx, OSPEEDR (0x08) to 11
4. Enable peripheral clock register - RCC (0x40021000), APB1ENR (0x1C), bit 19, to 1
5. Set pin to alternative function mode - GPIOx, MODER (0x00) to 10
6. Set Baud rate - USART (0x40004C00), BRR (0x0c) to:
7. Set USART control register 1 (CR1) - USART (0x40004C00), CR1 (0x00), bits 15-0:
8. Enable transmit and receive -  USART (0x40004C00), CR1 (0x00), bits 2 and 3 to 1
9. Enable USART - USART (0x40004C00), CR1 (0x00), bit 0 to 1

To consistently manage all variables, the `excercise_3_defines.s` file is imported into each file to have consistant variable names and values.

<br>

*Task A*
- Task A follows the common initialisation process outlined above with the `setup` function, following this, the `tx_loop` function loads both a pointer to the
string and the length of the string to be transmitted into the register, then `transmit` loops through the string, checks the char is ready to be transmitted,
increments to the next byte in the string, stores it in the transmit data register and decrements the remaining transmission length. After this process, the
program checks if the transmission length is above zero, if so it has a delay, then repeats the transmission loop, but if not it branches to the `tx_loop`.

*Task B*
- Task B starts with the same `setup` function, and then follows a similar form to task A. The `rx_loop` function loads a pointer to the location where the 
recieved data will be stored and how much space is reserved for this data. After this, the function tests for a frame error or an overrun error. if none of these 
are present the function checks if a new byte is ready to be read, and if so reads the byte. If any of these checks are not met, the loop is restarted and they are
checked again. Once the byte is read, the counter is incremented and it is checked whether or not this value matches the length of the string. If not, the next 
byte is read, although if so the file branches back to `rx_loop`, reading the string again.

*Task C*
- Task C simply transmitts a string exaclty how is done in task A, after this the file recieves a string and adds on a check for the terminating charachter (end of string) in the `rx_loop` after this value is reached the file stops receiving by branching to `rx_stop`.

*Task D*
- Task D runs the same function, although this function is for UART5, so it must aswell run a slightly variated function (same process, different const's) to 
initiate UART4. Once the ports are initialised, the `rx_loop` function runs the same error tests as task B, then forwards the byte to UART5 (PC12)

- next, in the `task_d_test.s`, the `tx_loop` function loads the same data into the register as task A, after this the `transmit` function completes the same check 
and pointer increment as task A. the transmitted bytes are then stored in the transmit_data register (`USART_TDR`), a delay occurs and the loop repeats

<br>

*Testing Processes*
- Testing for excercise 4 is difficult as to test for transmission, both task A and task B must be working correctly, and if an error occurs it will likley be 
unclear whether it was the tx file or the rx file which failed. Additionally, the transmission requires both boards to be running at the same baud rate and if the 
debugger is being used to step through the transmission file, it will not be transmitting at the correct rate and cause an error to be raised. In order to get 
around this, breakpoints were set at the point in the file where the string was supposed to be fully read. At this point the program would pause, and it could be 
confirmed that the correct data was transferred. This method was useful in conirming the functionality of the programs, although it was not very good at rectifying
what the problem was when the expected outcome was not met. To get around this we compared our code to verifyed code from other sources and was able to fix the 
bugs.


<br>
<br>

**Excercise 4: Hardware timers**
--

_Roles:_
- Angus McLean • 
- Joshua Novick • 
- Leon Ortega • 

_Description:_

<br>
<br>

**Excercise 5: Intergration excercise**
--

_Roles:_
- Angus McLean • 
- Joshua Novick • 
- Leon Ortega • 

_Description:_

