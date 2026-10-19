// Specter's release version.
//
// The Makefile injects the version from its VERSION variable with
// -DSPECTER_VERSION. This fallback keeps a hand compile (or a packaging recipe
// that invokes the compiler directly) from reporting an empty string. Bump it
// together with the Makefile, the READMEs, the CHANGELOG and the packaging
// recipes.
#pragma once

#ifndef SPECTER_VERSION
#define SPECTER_VERSION "0.1.1"
#endif
