# furry-telegram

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


Each task of exercise 1 has a common structure:
1. Iterate over each character in predefined string in `loop` function
2. Ensure character falls under target ASCII ranges (alphabetical) in `check_is_alpha` function
3. Apply task-specific operation(s)
4. Repeat until NULL is reached

_Note_: task-specific operations all utilise the 3rd MSB to 0 for upper-case and 1 for lower-case, set using bitmasks.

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

*Instructions:*
1. Input desired string into `string` variable in data section of each task_x.s file
2. Input desired case of `UPPER` or `LOWER` into line 29 in task_a 
3. Set breakpoint end of task_c.s file
4. View 0x20000000 in ASCII encoding
5. Enjoy converted strings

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
- Angus McLean • setup functions
- Joshua Novick • code assistance
- Leon Ortega • debugging

_Description:_

- Excercise 2 used the digital I/O functionality of the board, using the button as input and LED's as output to complete various
different tasks. Each program must begin with the initialisation of the GPIOE clock and setting the LED pins to output mode so they 
can be used to display information
<br>

*Task A*

1. Setup GPIO in `setup`
2. Convert decimal to binary 'tally' (eg. 3 converts to 0b00000111) for binary values of each LED output in `add_leds`
3. Enter `loop` for bitshifting left or right repeatedly to achieve rotation effect
4. Bits are shifted based on `CCW` variable. If `0` shifted left for CW, `1` shifted right for CCW. Shifting occurs with 'wrap around' (eg 0b1100 'left-shifted' to 0b1001) to 'loop' bits to the beginning to achieve the rotation effect
5. Delay before next bitshift for demonstration purposes (so LED changes occur at a noticable rate) in `delay`

*Task A Instructions:*
1. Input desired rotation direction by setting CCW rotation enable bit to 0 or 1 in `CCW`
2. Input desired number of LEDs to rotate as a hex value in `LED_NUM`
3. Run program, and enjoy rotating LEDS

*Task B*
- Task B follows the same intialisation of the clock and LED pins as done in task A. Following this, After this, the binary reading CCW from N 
on the STM, the LEDs represent the ASCII encoding of the character in binary (achieved with left-bitshift with wrapping). This method ensures
every char will have a unique LED pattern.

*Task B Instructions:*
1. Input desired character into `CHAR` variable in hex encoding
2. Run program, read encoded character from North bit counter-clockwise

*Task C*
- Task C follows a very similar method to task B although for this application, begining with the same initialisation, although the user input button is also
initiated by setting PA0 to input mode.The program then loops through a string which contains every letter in the alphabet, with the user input button
causing the loop to iterate. Additionally the program checks if it is at the end of the string on each iteration, if so it will recycle back to the begining.

*Task C Instructions:*
1. Input desired string into `string` variable
2. Run program, read each encoded character from North bit counter-clockwise
3. Press button for next character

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

*Task A Instructions:*
1. Input desired string into `string` variable
2. Connect UART5_rx source to PC12 on board
3. Connect grounds of STM boards
4. Run program

*Task B*
- Task B starts with the same `setup` function, and then follows a similar form to task A. The `rx_loop` function loads a pointer to the location where the 
recieved data will be stored and how much space is reserved for this data. After this, the function tests for a frame error or an overrun error. if none of these 
are present the function checks if a new byte is ready to be read, and if so reads the byte. If any of these checks are not met, the loop is restarted and they are
checked again. Once the byte is read, the counter is incremented and it is checked whether or not this value matches the length of the string. If not, the next 
byte is read, although if so the file branches back to `rx_loop`, reading the string again.

*Task A Instructions:*
1. Connecting UART5_tx source to PD2 on board
2. Connect grounds of STM boards
3. Run program

*Task C*
- Task C simply transmitts a string exaclty how is done in task A, after this the file recieves a string and adds on a check for the terminating charachter (end of string) in the `rx_loop` after this value is reached the file stops receiving by branching to `rx_stop`.

*Task D*
- Task D runs the same function, although this function is for UART5, so it must aswell run a slightly variated function (same process, different const's) to 
initiate UART4. Once the ports are initialised, the `rx_loop` function runs the same error tests as task B, then forwards the byte to UART5 (PC12)

- next, in the `task_d_test.s`, the `tx_loop` function loads the same data into the register as task A, after this the `transmit` function completes the same check 
and pointer increment as task A. the transmitted bytes are then stored in the transmit_data register (`USART_TDR`), a delay occurs and the loop repeats

*Task D Instructions:*
2. Connect UART5_tx source to PD2
3. Connect UART4_rx source to PC10
4. Connect grounds of STM boards
5. Run program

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
- Angus McLean • debugging and Task B functionality
- Joshua Novick • debugging and general functionality
- Leon Ortega • Task A, B and C

_Description:_
- Exercise 4 aimed to create a timer delay that runs independently in hardware, leaving the software free to do other things without worrying about handling counters and measuring time. The common initialisation process for delay is outlined as follows:

1. Enable Timer 2 - RCC (0x40021000), AHBENR (0x14), TIM2EN (bit 0) to 1
2. Enable Peripheral Clock - RCC (0x40021000), AHBENR (0x14), GPIOA_ENABLE/GPIOE_ENABLE (bit 17/21) to 1
3. Enable Discovery Board - GPIOE (0x48001000), MODER (0x00) to 1010101 01010101
4. Enable Button Input - GPIOE (0x48001000), MODER (0x00) to 11111100
5. Enable TIM2 counter - TIM2 (0x40000000), TIM_CR1 (0x00), CEN/ARPE (bit 0/7) to 1
6. Set prescaler value - TIM2 (0x40000000), TIM_PSC (0x28) to PRESCALER_VALUE
7. Trigger prescaler - TIM2 (0x40000000), TIM_EGR (0x14), UG (bit 0) to 1
8. Set-up values for calculations - R1 to delay_time, R2 to PRESCALER_VALUE, R3 to 0x8000
9. Scale delay time to work for prescaler - R1 to delay_time * 0x800 / PRESCALER_VALUE
10. Check for button input - Check GPIOA (0x48000000), IDR (0x10) is 1

To consistently manage all variables, the `definitions2.s` file is imported into each file to have consistant variable names and values.

<br>

*Task A*
- Please note, this code is in task_a2.s, not in task_a.s
- Task A follows the common initialisation process outlined above in the `task_c` function, and then the `delay_set_up` and `delay_button_check` functions. Once the button is pressed, the `delay_start` function resets the counter and starts the delay, with `delay_loop` polling the counter address, comparing it to the set delay time. Once the counter surpases the delay time, it loops back to `delay_button_check` function to wait to start the delay again.

*Task B*
- Please note, this code is in task_a2.s, not in task_a.s
- Task B follows the exact same process as Task A, but includes an LED initialisation to demonstrate that the code functions properly. This is done by enabling the LEDs between steps 9. and 10. above. Once the `delay_start` function resets the counter and starts the delay with `delay_loop` polling the counter address, the LED pattern is inverted to reflect that the delay has started. When it loops back to `delay_button_check` function to wait to start the delay again, the LEDs are re-inverted to reflect that the delay has ended.

*Task C*
- Task C follows the common initialisation process, as well as the same LED initialisation process as Task B. However, in the initialisation process, the TIM_ARR value is set between step 4. and 5.. After the initialisation process, and the `delay_set_up` and `delay_button_check` functions run, the functions work differently to Tasks A and B. Once the button is pressed, the `delay_start` function resets the counter and starts the delay. It then enables capture/compare 1 and resets all the flags in TIM_SR. The delay time value is then stored in TIM_CCR1. `delay_loop` the polling the TIM_SR address, checking when flags are raised. Once raised, it loops back to `delay_button_check` function to wait to start the delay again.

*Exercise 4 Instructions*
1. Input desired delay into `delay_time`
2. Set any prescaler value
3. Run program
4. Press button to change LEDs for inputted delay time

<br>

*Testing Processes*
- Testing for exercises 5 was aided through the implementation of LEDs in Task B. This allowed us to determine whether the delay was functioning as intended. There are a numerous points of failure due to each variable having a specific range of values it can be set to. The prescaler value must be between 0x1-0x10000, as outlined in the STM32 documentation. The delay_time value also has a limit, determined by my scaling process through `delay_set_up1` and `greater_div/lesser_div` functions. Based on the formula, delay_time * 0x800 / PRESCALER_VALUE, the scaled value cannot be less than 1. This is fine, although there is also an upper limit as this calculated value cannot be greater than the 65,535 at any point. The largest this value can be is found by 0xFFFF / (0x8000/PRESCALER_VALUE), with a minimum PRESCALER_VALUE resulting in 3.9 as a maximum delay_time, and a maximum PRESCALER_VALUE resulting in 78640.8 as a maximum delay_time. This maximum value should be calculated and checked, and helped with figuring out why the code was acting the way it was. 


<br>
<br>

**Excercise 5: Intergration excercise**
--

_Roles:_
- Angus McLean • 
- Joshua Novick • 
- Leon Ortega • 

_Description:_
- Exercise 5 requires the transmission between three seperate boards, hence the code has been setup in three assembly files to be uploaded to each board A, B and C. All of the functionality required in this exercise has been covered over previous work done, hence most of the effort needed is towards integration between these modules.


*Board A*
- Board A begins with all of the initialisation, this is modularised in the functions `setup_UART`, `setup_LEDS` and `setup_BTTN` which intilises the UART 5 transmission, the LED's and the button respectively in the same fashion that was done in previous exercises. Then the `tx_byte` function displays the current char in binary form onto the LED's. The function then has a delay and waits for a button press to cycle to the next char in the string. This will continue until the end of string char is met.

*Board B*
- Board B needs to read in the UART5 transmission from board A, then transmit this data using UART4 to board B, while displaying the data. This is done with the
functions `setup_UART4_tx`,  `setup_UART5_rx` and `setup_LEDS`. Once this is done, the `rx_loop` function works by in the same way as task 3.B, although it will
store the read char into the LED register, additionally before the next char is loaded, the `delay` function is run. This function delays the tx by a variable amount of time specified with the Delay function takes the current element of the `PRESCALER_VALUES` array and uses that as the current prescaler. This the next element of this array is set as the prescaler value on the button press command.


*Board C*
- Finally, Board C initialises LED's the UART4 read with the `UART4_rx` and `setup_LED` functions, then simply runs the `rx_loop` which does the same checks as performed in the other tasks, and saves the read char into the LED register for it to be displayed.

*Instructions*
1. Load board_a, board_b, board_c onto 3 different boards
2. Input desire delay time between board_b and board_c into `delay_time` on board_b
3. Connect grounds of board_a and board_b, then board_b and board_c
4. Connect PC12 of board_a to PD2 of board_b
5. Connect PC10 of board_b to PC11 of board_c
6. Press button on board_a to change transmitting character
7. Press button on board_b to chance prescaler value (does not affect delay time)

_Testing Process_
- Exercise 5 was compliled almost completely out of code that had been externally tested in the other exercises, additionally the code used was designed to be
sufficiently modular so it could be collated to put together this exercise. As a result, most of the testing process were integration testing. Before testing for 
functionality between all three boards, we planned to test the transmission between board A -> B and board B -> C with the delay. Additionally, the delay was 
tested at its upper and lower bounds. Finally the system was put together and tested as one product, this included ensuring the same message was transmitted to 
each board, transmission still worked when data was inputted before the delay on board 2 was finished, and transmission stoped when the null char was transmitted. 
These tests were important in ensuring we were able to outline all functionality of the code, and meet the specifications.
