#!/bin/bash

../../urtl_asm_src/urtl_asm -c turbo9_urtl.mac -a turbo9_urtl.asm -d 2 || exit 1

mv *.v ../.

