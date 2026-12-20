# Third-party notices / 第三方声明

## Balatro Advisor

Based on [Balatro Advisor by Frye](https://github.com/fryezero/balatro-advisor/tree/610188db127ca63063e9187811c188860b43eed4), copyright (c) 2026 Frye. The Advisor code and its CN modifications are distributed under the [MIT License](LICENSE). Changes include the Simplified Chinese sidebar, expanded discard search, input handling, installer updates and tests. This is an independently maintained edition.

## Steamodded compatibility patch

[Steamodded 26.1002.0](https://github.com/Steamodded/smods/tree/26.1002.0) is maintained by the Steamodded contributors. The compatibility patch in the upstream Advisor snapshot changes child replacement in the [scoring UI](https://github.com/Steamodded/smods/blob/26.1002.0/src/utils.lua) to keep the child list contiguous when Divvy’s Preview is present.

The following patch material, including the Steamodded source excerpts, is distributed under the [GNU General Public License version 3](LICENSES/GPL-3.0.txt), without warranty. The patch was imported from the Advisor snapshot on 2026-12-20. The CN edition retains the same change.

- [Unified source patch](patches/smods-utils-nil-hole.patch)
- [Python patcher](scripts/patch_smods.py), including its Lua source and replacement blocks
- [PowerShell installer](scripts/install.ps1), Steamodded patch in `Patch-Steamodded`

The root MIT notice does not replace the terms for this material. The [upstream GPL text](https://github.com/Steamodded/smods/blob/26.1002.0/LICENSE) is included here in full.

## External downloads

Full installation fetches [Lovely Injector](https://github.com/ethangreen-dev/lovely-injector), [Steamodded](https://github.com/Steamodded/smods) and [Divvy’s Preview](https://github.com/DivvyCr/Balatro-Preview) from their respective projects. Their separate licenses apply. Balatro itself must be obtained separately. Do not include game binaries, personal saves or sync credentials in a contribution.
