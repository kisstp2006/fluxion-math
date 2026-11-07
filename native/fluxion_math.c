/* SPDX-License-Identifier: BSL-1.0 */

/* Every function of fluxion_math.h once more as an exported symbol, for a
 * caller that cannot inline a header: a DLL loaded by .NET, a language
 * binding, a debugger. */
#define FX_MATH_EXPORT
#include "fluxion_math.h"
