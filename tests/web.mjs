// SPDX-License-Identifier: BSL-1.0
import { loadMath } from '../web/fluxion_math.mjs';
export async function testMathWasm(bytes) {
    const library = await loadMath(bytes), c = library.exports;
    const p = library.allocate(1024);
    const view = () => new DataView(c.memory.buffer);
    const set = (at, values) => values.forEach((v, i) => view().setFloat32(at + i * 4, v, true));
    const get = (at, count) => Array.from({ length: count }, (_, i) => view().getFloat32(at + i * 4, true));
    const require = ok => { if (!ok) throw new Error('Math WASM assertion failed'); };
    const close = (a, b) => Math.abs(a - b) <= 1e-4 * Math.max(1, Math.abs(b));
    require(c.fxm_abi_version() === 1);
    set(p, [1, 0, 0]); set(p + 16, [0, 1, 0]);
    c.fxm_vec3_cross(p + 32, p, p + 16); require(get(p + 32, 3).join() === '0,0,1');
    set(p + 48, [0, 0, 0]); require(c.fxm_vec3_try_norm(p + 32, p + 48) === 0);
    require(get(p + 32, 3).join() === '0,0,1');
    c.fxm_quat_from_euler(p + 64, 0.3, 0.7, -0.2);
    set(p + 80, [3, 4, 5]); set(p + 96, [2, 3, 4]);
    c.fxm_mat4_from_trs(p + 128, p + 80, p + 64, p + 96);
    require(c.fxm_mat4_inverse(p + 192, p + 128) === 1);
    c.fxm_mat4_mul(p + 256, p + 128, p + 192);
    require(get(p + 256, 16).every((v, i) => close(v, i % 5 === 0 ? 1 : 0)));
    set(p + 320, [Math.PI / 3, 1.5, 0.1, 100]);
    [1, 1, 1, 0].forEach((v, i) => view().setUint32(p + 336 + i * 4, v, true));
    c.fxm_projection_perspective(p + 384, p + 320);
    require(c.fxm_mat4_is_finite(p + 384) === 1);
    set(p + 448, [0, 0, -0.1]); require(c.fxm_mat4_project(p + 464, p + 384, p + 448) === 1);
    require(close(get(p + 464, 3)[2], 1));
    set(p + 448, [0, 0, -100]); require(c.fxm_mat4_project(p + 464, p + 384, p + 448) === 1);
    require(close(get(p + 464, 3)[2], 0));
    for (let kind = 0; kind < 31; ++kind) {
        require(close(c.fxm_ease_apply(kind, 0), 0)); require(close(c.fxm_ease_apply(kind, 1), 1));
    }
    require(Number.isNaN(c.fxm_ease_apply(31, 0.5)));
    library.free(p);
    console.log('Standalone Math WASM: layout, vectors, inverses, projections and easing passed');
}
if (typeof process !== 'undefined' && process.argv[1]?.endsWith('web.mjs')) {
    const { readFile } = await import('node:fs/promises');
    await testMathWasm(await readFile(process.argv[2]));
}
