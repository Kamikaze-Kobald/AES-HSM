/* Usage:
//   ./aes_client <port> -e "some text"	  -> prints ciphertext as hex
//   ./aes_client <port> -d <ciphertext hex> -> prints plaintext

*///
// ECB mode with PKCS#7 padding. Each 16-byte block is sent to the FPGA as
// 16 data bytes (byte 0 first) + 1 op byte (1 = encrypt, 0 = decrypt),
// and 16 bytes come back. Testing only: ECB leaks repeated blocks.

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <termios.h>

#define BLK 16

const char* PRGM_NAME = "[ AESClient ]";

int open_port(const char *path)
{

	int fd = open(path, O_RDWR | O_NOCTTY);
	if (fd < 0)
	{
		perror("open");
		return -1;
	}

	struct termios tio;
	if (tcgetattr(fd, &tio) < 0)
	{
		perror("tcgetattr");
		close(fd);
		return -1;
	}

	cfmakeraw(&tio);
	cfsetispeed(&tio, B9600);
	cfsetospeed(&tio, B9600);
	tio.c_cflag &= ~(PARENB | CSTOPB | CSIZE);
	tio.c_cflag |= CS8 | CLOCAL | CREAD;
	tio.c_cc[VMIN]  = 0;
	tio.c_cc[VTIME] = 20; // 2 seconds per read()

	if (tcsetattr(fd, TCSANOW, &tio) < 0)
	{
		perror("tcsetattr");
		close(fd);
		return -1;
	}

	tcflush(fd, TCIOFLUSH);
	return fd;
}

// Send a block, read a block
int do_block(int fd, const unsigned char *in, unsigned char *out, int encrypt)
{
	unsigned char tx[BLK + 1];
	memcpy(tx, in, BLK);
	tx[BLK] = encrypt ? 1 : 0;

	if (write(fd, tx, sizeof tx) != (ssize_t)sizeof tx)
	{
		perror("write");
		return -1;
	}
	tcdrain(fd);

	size_t got = 0;
	while (got < BLK)
	{
		ssize_t r = read(fd, out + got, BLK - got);
		if (r < 0) {
			perror("read");
			return -1;
		}
		if (r == 0) { fprintf(stderr, "%s Timeout: got %zu of %d bytes\n", PRGM_NAME, got, BLK); return -1; }
		got += (size_t)r;
	}
	return 0;
}

int hexval(char c)
{
	if (c >= '0' && c <= '9') return c - '0';
	if (c >= 'a' && c <= 'f') return c - 'a' + 10;
	if (c >= 'A' && c <= 'F') return c - 'A' + 10;
	return -1;
}

int main(int argc, char **argv)
{
	if (argc != 4 || (strcmp(argv[2], "-e") != 0 && strcmp(argv[2], "-d") != 0))
	{
		fprintf(stderr, "%s Usage: %s <port> -e \"text\"\n\t%s <port> -d <hex>\n", PRGM_NAME, argv[0], argv[0]);
		return 1;
	}

	int encrypt = (argv[2][1] == 'e');
	const char *arg = argv[3];
	size_t alen = strlen(arg);

	unsigned char *in, *out;
	size_t total;

	if (encrypt) {
		size_t pad = BLK - (alen % BLK); // 1..16 (at least 1 byte)
		total = alen + pad;
		in = malloc(total);
		out = malloc(total);
		if (!in || !out)
		{
			perror("malloc");
			return 1;
		}
		memcpy(in, arg, alen);
		memset(in + alen, (int)pad, pad);
	}
	else
	{
		if (alen == 0 || alen % (2 * BLK) != 0)
		{
			fprintf(stderr, "%s Ciphertext hex length must be a non-zero multiple of 32\n", PRGM_NAME);
			return 1;
		}
		total = alen / 2;
		in = malloc(total);
		out = malloc(total);
		if (!in || !out)
		{
			perror("malloc");
			return 1;
		}

		for (size_t i = 0; i < total; i++)
		{
			int hi = hexval(arg[2 * i]), lo = hexval(arg[2 * i + 1]);
			if (hi < 0 || lo < 0)
			{
				fprintf(stderr, "%s invalid hex character\n", PRGM_NAME);
				return 1;
			}
			in[i] = (unsigned char) (hi << 4 | lo);
		}
	}

	int fd = open_port(argv[1]);
	if (fd < 0) return 1;

	for (size_t off = 0; off < total; off += BLK)
	{
		if (do_block(fd, in + off, out + off, encrypt) < 0)
		{
			close(fd);
			return 2;
		}
	}
	close(fd);

	if (encrypt)
	{
		for (size_t i = 0; i < total; i++) printf("%02x", out[i]);
		printf("\n");
	}
	else
	{
		unsigned char pad = out[total - 1];
		int ok = (pad >= 1 && pad <= BLK && pad <= total);
		for (size_t i = 0; ok && i < pad; i++)
			if (out[total - 1 - i] != pad) ok = 0;
		if (!ok)
		{
			fprintf(stderr, "%s bad padding (wrong key, or corrupted ciphertext)\n", PRGM_NAME);
			return 3;
		}
		fwrite(out, 1, total - pad, stdout);
		printf("\n");
	}
	free(in);
	free(out);
	return 0;
}
