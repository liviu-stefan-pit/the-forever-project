#!/usr/bin/env node
/**
 * Draws ForeverGuide's navigation art (own art, no game files) as uncompressed 32-bit TGAs, 64×64, white fill with a
 * dark outline:
 *   addon/ForeverGuide/media/arrow.tga   points straight up
 *   addon/ForeverGuide/media/here.tga    check mark, shown on arrival
 *   addon/ForeverGuide/media/mark.tga    points down, over the NPCs and monsters of the step
 * and, in colour, for the window:
 *   addon/ForeverGuide/media/grip.tga     the corner that resizes it (16×16)
 *   addon/ForeverGuide/media/box.tga      an empty check box (16×16)
 *   addon/ForeverGuide/media/gear.tga     the menu button of the tracker's header (32×32, white: tinted in game)
 *
 * The addon tints it with SetVertexColor and turns it with Texture:SetRotation. Deterministic output: the
 * same bytes on every run, so the file only changes when this script does.
 *
 *   node web/scripts/forever-guide-arrow.mjs
 */
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const repo = resolve(dirname(fileURLToPath(import.meta.url)), "..", "..");
const SIZE = 64;
const SAMPLES = 4; // 4×4 supersampling per pixel

// Arrow head pointing up, in unit coordinates (y grows downwards).
const INNER = [
  [0.5, 0.1],
  [0.84, 0.86],
  [0.5, 0.68],
  [0.16, 0.86],
];
// Check mark: the player is there.
const CHECK = [
  [0.16, 0.54],
  [0.28, 0.42],
  [0.42, 0.56],
  [0.74, 0.2],
  [0.86, 0.32],
  [0.43, 0.8],
];
// The marker over a head.
const MARK = [
  [0.5, 0.84],
  [0.12, 0.3],
  [0.5, 0.42],
  [0.88, 0.3],
];
const OUTLINE = 0.03; // outline width in unit coordinates

function inside(poly, x, y) {
  let hit = false;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    const [xi, yi] = poly[i];
    const [xj, yj] = poly[j];
    if (yi > y !== yj > y && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) hit = !hit;
  }
  return hit;
}

function segDist(px, py, [ax, ay], [bx, by]) {
  const dx = bx - ax;
  const dy = by - ay;
  const t = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)));
  return Math.hypot(px - (ax + t * dx), py - (ay + t * dy));
}

function edgeDist(poly, x, y) {
  let d = Infinity;
  for (let i = 0, j = poly.length - 1; i < poly.length; j = i++) d = Math.min(d, segDist(x, y, poly[j], poly[i]));
  return d;
}

function render(shape, size = SIZE) {
  const header = Buffer.alloc(18);
  header[2] = 2; // uncompressed true-colour
  header.writeUInt16LE(size, 12);
  header.writeUInt16LE(size, 14);
  header[16] = 32;
  header[17] = 0x28; // 8 alpha bits, top-left origin
  const px = Buffer.alloc(size * size * 4);
  for (let row = 0; row < size; row++) {
    for (let col = 0; col < size; col++) {
      let fill = 0;
      let edge = 0;
      for (let sy = 0; sy < SAMPLES; sy++) {
        for (let sx = 0; sx < SAMPLES; sx++) {
          const x = (col + (sx + 0.5) / SAMPLES) / size;
          const y = (row + (sy + 0.5) / SAMPLES) / size;
          const inPoly = inside(shape, x, y);
          const near = edgeDist(shape, x, y) <= OUTLINE;
          if (inPoly && !near) fill++;
          else if (inPoly || near) edge++;
        }
      }
      const n = SAMPLES * SAMPLES;
      const a = (fill + edge) / n;
      // Premultiplied mix of white fill and a dark outline, stored straight (not premultiplied).
      const grey = a > 0 ? Math.round((255 * fill + 40 * edge) / (fill + edge)) : 0;
      const o = (row * size + col) * 4;
      px[o] = grey; // B
      px[o + 1] = grey; // G
      px[o + 2] = grey; // R
      px[o + 3] = Math.round(a * 255);
    }
  }
  return Buffer.concat([header, px]);
}

/** A picture in colour: paint(x, y) gives [r, g, b] or nothing, in unit coordinates. */
function picture(paint, size) {
  const header = Buffer.alloc(18);
  header[2] = 2;
  header.writeUInt16LE(size, 12);
  header.writeUInt16LE(size, 14);
  header[16] = 32;
  header[17] = 0x28;
  const px = Buffer.alloc(size * size * 4);
  for (let row = 0; row < size; row++) {
    for (let col = 0; col < size; col++) {
      const sum = [0, 0, 0];
      let hits = 0;
      for (let k = 0; k < SAMPLES * SAMPLES; k++) {
        const c = paint((col + ((k % SAMPLES) + 0.5) / SAMPLES) / size, (row + (Math.floor(k / SAMPLES) + 0.5) / SAMPLES) / size);
        if (!c) continue;
        hits++;
        c.forEach((v, i) => (sum[i] += v));
      }
      const o = (row * size + col) * 4;
      if (hits) [px[o + 2], px[o + 1], px[o]] = sum.map((v) => Math.round(v / hits));
      px[o + 3] = Math.round((255 * hits) / (SAMPLES * SAMPLES));
    }
  }
  return Buffer.concat([header, px]);
}

const BRONZE = [0xe0, 0xb8, 0x5a];
const DARK = [0x1c, 0x15, 0x0f];
/** Three lines across the lower right corner. */
function grip(x, y) {
  const d = x + y - 1;
  return d >= 0 && d % 0.36 < 0.16 ? BRONZE : null;
}

/** A frame. */
function box(x, y) {
  const d = Math.max(Math.abs(x - 0.5), Math.abs(y - 0.5));
  return d > 0.46 ? null : d > 0.36 ? BRONZE : DARK;
}

/** A cog wheel: eight teeth around a ring. */
function gear(x, y) {
  const dx = x - 0.5;
  const dy = y - 0.5;
  const r = Math.hypot(dx, dy);
  const turn = ((Math.atan2(dy, dx) / (Math.PI * 2)) * 8 + 8) % 1;
  const outer = turn < 0.5 ? 0.47 : 0.36;
  return r <= outer && r >= 0.15 ? [255, 255, 255] : null;
}

function main() {
  for (const [name, shape] of [["arrow", INNER], ["here", CHECK], ["mark", MARK]]) {
    const out = join(repo, `addon/ForeverGuide/media/${name}.tga`);
    mkdirSync(dirname(out), { recursive: true });
    writeFileSync(out, render(shape));
    console.log(`[arrow] wrote ${out}`);
  }
  for (const [name, paint, size] of [["grip", grip, 16], ["box", box, 16], ["gear", gear, 32]]) {
    const out = join(repo, `addon/ForeverGuide/media/${name}.tga`);
    writeFileSync(out, picture(paint, size));
    console.log(`[arrow] wrote ${out}`);
  }
}

main();
