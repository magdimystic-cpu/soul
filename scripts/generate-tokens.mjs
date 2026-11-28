#!/usr/bin/env node
/**
 * Generates platform outputs from packages/shared-config/tokens/soul.tokens.json:
 *   - apps/mobile/lib/core/theme/soul_tokens.dart   (Flutter)
 *   - apps/admin/src/styles/tokens.generated.css      (Admin CSS variables)
 *
 * Usage: node scripts/generate-tokens.mjs [--check]
 *   --check  exits with code 1 if the committed outputs are out of date.
 */
import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const tokens = JSON.parse(
  readFileSync(resolve(root, 'packages/shared-config/tokens/soul.tokens.json'), 'utf8'),
);
const check = process.argv.includes('--check');
const HEADER =
  'GENERATED FILE — do not edit. Source: packages/shared-config/tokens/soul.tokens.json';

const hexToDart = (hex) => `Color(0xFF${hex.replace('#', '').toUpperCase()})`;
const kebab = (s) => s.replace(/[A-Z]/g, (m) => `-${m.toLowerCase()}`);

function dartPalette(className, palette) {
  const lines = Object.entries(palette).map(
    ([k, v]) => `  static const Color ${k} = ${hexToDart(v)};`,
  );
  return `abstract final class ${className} {\n${lines.join('\n')}\n}\n`;
}

function buildDart() {
  const t = tokens;
  const num = (obj, cls) =>
    `abstract final class ${cls} {\n${Object.entries(obj)
      .map(([k, v]) => `  static const double ${k} = ${Number(v).toFixed(1)};`)
      .join('\n')}\n}\n`;
  const grad = Object.entries(t.gradient)
    .map(([k, v]) => `  static const List<Color> ${k} = [${v.map(hexToDart).join(', ')}];`)
    .join('\n');
  const motion = Object.entries(t.motion)
    .map(([k, v]) => `  static const Duration ${k} = Duration(milliseconds: ${v});`)
    .join('\n');
  const type = Object.entries(t.typography.scale)
    .map(
      ([k, v]) =>
        `  static const SoulTypeToken ${k} = SoulTypeToken(size: ${v.size.toFixed(1)}, weight: ${v.weight}, height: ${v.lineHeight});`,
    )
    .join('\n');
  return `// ${HEADER}
// ignore_for_file: public_member_api_docs

import 'package:flutter/painting.dart';

${dartPalette('SoulDarkPalette', t.color.dark)}
${dartPalette('SoulLightPalette', t.color.light)}
abstract final class SoulGradients {
${grad}
}

${num(t.spacing, 'SoulSpacing')}
${num(t.radius, 'SoulRadius')}
abstract final class SoulMotion {
${motion}
}

abstract final class SoulFonts {
  static const String arabic = '${t.typography.fontFamily.arabic}';
  static const String latin = '${t.typography.fontFamily.latin}';
}

class SoulTypeToken {
  const SoulTypeToken({required this.size, required this.weight, required this.height});
  final double size;
  final int weight;
  final double height;
}

abstract final class SoulTypeScale {
${type}
}
`;
}

function buildCss() {
  const vars = (palette) =>
    Object.entries(palette)
      .map(([k, v]) => `  --soul-${kebab(k)}: ${v};`)
      .join('\n');
  const spacing = Object.entries(tokens.spacing)
    .map(([k, v]) => `  --soul-space-${k}: ${v}px;`)
    .join('\n');
  const radius = Object.entries(tokens.radius)
    .map(([k, v]) => `  --soul-radius-${k}: ${v}px;`)
    .join('\n');
  const grads = Object.entries(tokens.gradient)
    .map(([k, v]) => `  --soul-gradient-${k}: linear-gradient(135deg, ${v.join(', ')});`)
    .join('\n');
  return `/* ${HEADER} */
:root,
[data-theme='dark'] {
${vars(tokens.color.dark)}
}

[data-theme='light'] {
${vars(tokens.color.light)}
}

:root {
${spacing}
${radius}
${grads}
  --soul-motion-fast: ${tokens.motion.fast}ms;
  --soul-motion-normal: ${tokens.motion.normal}ms;
  --soul-motion-slow: ${tokens.motion.slow}ms;
}
`;
}

const outputs = [
  [resolve(root, 'apps/mobile/lib/core/theme/soul_tokens.dart'), buildDart()],
  [resolve(root, 'apps/admin/src/styles/tokens.generated.css'), buildCss()],
];

let stale = false;
for (const [file, content] of outputs) {
  const current = existsSync(file) ? readFileSync(file, 'utf8') : null;
  if (check) {
    if (current !== content) {
      console.error(`✗ out of date: ${file}`);
      stale = true;
    } else console.log(`✓ up to date: ${file}`);
  } else {
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, content);
    console.log(`✓ wrote ${file}`);
  }
}
if (stale) process.exit(1);
