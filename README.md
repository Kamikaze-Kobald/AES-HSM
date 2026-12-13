# Background

The Advanced Encryption Standard (AES) is a modern cipher used by federal infrastructure and large organizations to send confidential messages and secure files. Chosen by NIST in 2001, it is a symmetric block cipher, meaning one private key is used to encrypt/decrypt a fixed length (block) of data. Starting with 16 bytes of text, it functions by performing several cycles of operations to permute and scramble the data:

- SubBytes(): Permutes and replaces each byte in the block using a pseudorandom table called an S-box, ensuring the result doesn't have any recurring patterns.
- ShiftRows() and MixColumns(): Mixes the bytes around using matrix operations, so that small changes in the original cascade into a completely new result.
- AddRoundKey(): Calculates a new key from the original for each round of operations and xors it with the block, making the result unique to each key.
- This algorithm can be used to encrypt gigabytes of files and messages at a time, so it should be efficient. The matrix operations involved, when performed in compiled code, tend to be time-costly, so AES can much slower when programmed into a computer.

 

# Implementation

Conveniently, these operations can each almost entirely be reduced to combinational logic, making AES overall very fast when implemented in hardware. This project is a rudimentary cryptographic module for file encryption using AES-128 the FPGA board. Hardware cryptographic modules and HSMs are becoming more widely used, with most high-end communication devices, military equipment, and high-security systems incorporating some form of one. This one connects via USB to a computer and communicates over UART to transmit blocks of data. Using a small C wrapper, the computer is able to encrypt and decrypt data by sending it through the board. This has 2 benefits:
1. As stated before, an HSM would be an effective hardware accelerator, making the process much more efficient - especially for large amounts of text.
2. The module generates a key internally on initialization, rather than being sent one. This means that data encrypted by it cannot be decrypted by anything else. Even if an attacker were to run the bitstream on another board, they would have a different key; the only way to decrypt that data is through the original board. 

The implementation consists of a top-level state machine, which decides whether read, encrypt, decrypt, or write data, as well as controlling the status and progress indicators. The UART module is fairly simple and can just be pulled off the internet, and the encryption and decryption modules are almost identical. They are controlled by a state machine that cycles through the 10 rounds of operations before outputting and flagging the result and resetting. This includes each operation, as well as a module called the key schedule, which generates each round key - an accumulator fits this well because each round key is generated from the previous one. If you have any questions or critiques, let me know!

Currently, the manual key generation makes it insecure, as it limits the key to 2<sup>16</sup> possible values. Hopefully I'll replace this with some pseudorandom algorithm in the future.
