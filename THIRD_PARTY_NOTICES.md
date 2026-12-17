# Third-Party Notices

MossKit depends on or contains material associated with the projects listed
below. Each project remains subject to its own license and notice requirements.

## Package Dependencies

| Package | Resolved version | License | Source |
|---|---:|---|---|
| MMKV | `2.4.0` | BSD-3-Clause, with additional bundled third-party notices | [Tencent/MMKV](https://github.com/Tencent/MMKV) |

MMKV's distributed license file includes notices for bundled third-party
components. Applications distributing MMKV are responsible for retaining the
applicable license texts and acknowledgments from the resolved dependency.

## Incorporated Source Material

### CrowdinSDK

`Locale.preferredLocalizations` in
`iOSMossKit/Classes/Foundation/Category/Locale+Additions.swift` is adapted from
[CrowdinSDK](https://github.com/crowdin/mobile-sdk-ios), which is distributed
under the MIT License:

```text
MIT License

Copyright (c) Crowdin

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

### nostr-sdk-ios

`hexString`, `base5` and `base8FromBase5()` in
`iOSMossKit/Classes/Foundation/Category/Data+Encoding.swift` are adapted from
[nostr-sdk-ios](https://github.com/nostr-sdk/nostr-sdk-ios)
(`Sources/NostrSDK/Data+Encoding.swift`). nostr-sdk-ios copied that file from
[planetary-social/nos](https://github.com/planetary-social/nos), whose author,
Matthew Lorentz, granted permission to redistribute it under the MIT License.
nostr-sdk-ios is distributed under the MIT License:

```text
MIT License

Copyright (c) 2023 Nostr SDK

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
