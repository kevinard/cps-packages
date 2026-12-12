# apps/canopa-laptop-desktop

This metapackage adds the Canopa session and its oo7 secret service
integration to `system/canopa-laptop`. Audio and the Intel VA-API driver,
which revision 1 required here, now come from `system/canopa-desktop` and
`system/canopa-gpu-intel` through `system/canopa-laptop`.
The Canopa greetd configuration is provided at
`/usr/share/canopa/greetd/canopa.toml`. Select it when configuring the
target installation; `system/canopa-desktop`'s preset enables greetd.
