<!-- SPDX-License-Identifier: LGPL-2.1-only
Licensed under GNU LGPL version 2.1 only; https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html . See LICENSE at repository root. -->
Modify the current ASM implementation Rocq-copy/LPL/ASM/. 

Alter the structure of ASM: 
- Simply the state of ASM: A state does not contain any variable-value pairs. It only contains a set of propositions (as the old one). 
- Remove the function for entirely encoding an ASM into a regular program. We do not need it for deductions. We only need unfold_at. Remove the old benchmarks that rely on this function. 
- Adapt all the files in ASM to these changes: remove any redundant parts; revise the places that need to be updated accordingly.  


- If cannot remove any files, write the cmd needed for the user to execute to remove the files in a .txt file so that the user can execute it manually. Also tell the user how to use the cmd in this file. 
- If having any problems, stop and interact with the user before proceeding. 