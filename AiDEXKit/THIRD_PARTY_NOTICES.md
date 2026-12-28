# Third-party notices

## Native GATT protocol evidence

The native implementation was independently written from protocol descriptions
and standard cryptographic algorithms. No GPL/unlicensed source was copied or
ported from the reference implementations:

- [ctqvva/JugglucoNG native AiDEX protocol](https://github.com/ctqvva/JugglucoNG/tree/82bc2fb7823be5dbce69c1f98c5d5a406112646c/Common/src/main/java/tk/glucodata/drivers/aidex/native),
  commit 82bc2fb7823be5dbce69c1f98c5d5a406112646c.
- The locally archived iGlucco protocol research in this project.

AES-CFB128 vectors are from NIST SP 800-38A F.3. MD5 challenge/IV derivation
follows the existing sensor protocol.

## AiDEX advertisement protocol reference

The advertisement layout and checksum behavior were implemented from the public
protocol description and independent readers in:

- <https://github.com/Arrow36/aidex-x-linx-ble-reader>
- Copyright (c) 2026 Arrow36
- MIT License

No source code from that repository was copied into AiDEXKit. The notice below
is preserved because the protocol implementation is derived from its published
description.

```text
MIT License

Copyright (c) 2026 Arrow36

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
