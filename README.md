# furry-telegram
-

**furry-telegram • Group 4**

**Group Members:**

- Angus McLean • amcl3020
- Joshua Novick • jnov2494
- Leon Ortega • lort4112


**Exercise 1:**

_Roles:_
- Angus McLean • String verification
- Joshua Novick • Task B
- Leon Ortega • Task C

_Description:_

a common testing process of the input string is run for all three tasks in excercise one.
this testing process works by looping through each char in the input string and running multiple checks on it
these checks include ensuring the char is within the range of ascii letters in upper case and lower case. if not, 
the program will skip that char and continue to the next one. Additionally the program will check for the null 
terminator charachter, in which case the program will end as the end of the string has been met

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

*Testing processes*
- A premade plan for testing before the code is written is important to ensure that any edge cases are met, and the program
fully satisfys the design brief. The plan includes testcases of different inputs to each of the tasks that are abnormal,
ensuring the code can deal with all inputs. Examples of these testcases is inputting non-alphabetical strings, empty strings,
and long strings. In addition to this, further specific testcases were built for each task A,B and C to seperatly test their
functionality. The output of each of these programs was observed by setting a breakpoint right before the end of each program 
and using the memory viewer to view the edited strings. Viewing these strings allowed us to confirm functionality in the programs
and rectify any errors.

**Exercise 2:**

_Roles:_
- Angus McLean • base function coding
- Joshua Novick • code assistance
- Leon Ortega • debugging

_Description:_

Excercise 2 used the digital I/O functionality of the board, using the button as input and LED's as output to complete various
different tasks.

*Task A*
- Task A 


*Task B*
*Task C*

