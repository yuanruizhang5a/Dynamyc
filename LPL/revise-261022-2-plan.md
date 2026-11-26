<!-- SPDX-License-Identifier: LGPL-2.1-only
Licensed under GNU LGPL version 2.1 only; https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html . See LICENSE at repository root. -->
Revise the current code in Rocq-copy/LPL. 

Current ``formula`` contains also non-primitive operators such as `Falsity`, `Disj`, `Impl`, `Ex`, `DualSuffix`, and `Diamond`. Redefine ``formula``, let it only contain primitive operators, and define other non-primitive ones according to primitive ones. 

Adjust other parts of the code to this change. 

After the revision, refine the whole code in Rocq-copy/LPL to improve its clarity and readability while preserving its original logic and functionality.