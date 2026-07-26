# Privacy Label Worksheet

This worksheet records the answers that must be copied into AppGallery Connect privacy labels and privacy descriptions. Final values must be rechecked in AGC before release.

## Current App Design

- Account login: no.
- Network service dependency: no.
- Cloud sync: no.
- Advertising: no.
- Analytics SDK: no.
- Payment: no.
- Social sharing SDK: no.
- Location, camera, microphone, contacts, calendar, SMS, phone, health, clipboard, nearby device, or file upload permission: no.
- Declared `requestPermissions` in `entry/src/main/module.json5`: none.

## Local Data

| Data | Stored where | Purpose | Leaves device |
| --- | --- | --- | --- |
| Disclaimer accepted flag | local Preferences/app state | avoid repeatedly showing the same disclaimer | no |
| Recent tools | local Preferences/app state | quick entry for repeated work | no |
| Favorite tools | local Preferences/app state | user-selected shortcuts | no |
| Calculation history | local Preferences/app state | local review of recent calculations | no |

## AGC Entry Guidance

- Personal information collection: yes, to remain consistent with the published AGC-hosted policy's disclosure of device-local processing.
- Data items: `收藏记录`, `应用设置信息`, and custom local data `工程计算输入参数、计算结果、历史记录、最近使用工具和免责声明确认状态`.
- Purpose: implement requested app functions.
- Collection mode: only while the user actively uses the relevant function; no background collection.
- Storage: current device local storage only; no server upload and no cross-border transfer.
- Third-party sharing: none for V1 design.
- Sensitive permissions: none for V1 design.
- Privacy policy: `https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1997433805203320704`.
- Privacy statement/label result must match the final HAP permission scan in AGC.

## Release Gate

This worksheet is not enough by itself. Release is blocked until AGC privacy labels and privacy policy are configured and the final AGC scan confirms the same permission/data behavior.
