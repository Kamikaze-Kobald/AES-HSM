Rudimentary Demo HSM on FPGA

# Overview
- Artix-7
- AES-128
- At least 5 submodules, an accumulator, and an FSM
- Possible control:
	- Generate key on init (preferably from random process, better demonstration if from switches)
	- Read plain or ciphertext (UART via USB)
	- encrypt/decrypt
#Main

#I/O
UART via USB?

# AES
KeyExpansion
AddRoundKey
SubBytes
ShiftRows
MixColumns

# UART
UART
UART_RX
UART_TX

# Keygen
Just use a predefined seed for now.


# Modules
