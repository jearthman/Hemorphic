// shader host block: the frame uniform every shader reads as `frame.`.
struct Frame {
  resolution: vec2f,
  time: f32,
  dpr: f32,
  pointer: vec2f,
  seed: f32,
  pad0: f32,
}
@group(0) @binding(0) var<uniform> frame: Frame;
// shader prelude: helpers every shader may call. Integer hashing only (pcg3d), so the GPU and
// the CPU reference agree bit for bit on the noise lattice.

const PI: f32 = 3.14159265;
const TAU: f32 = 6.28318531;

// Jarzynski & Olano, "Hash Functions for GPU Rendering" (2020).
fn pcg3d(v0: vec3u) -> vec3u {
  var v = v0 * 1664525u + 1013904223u;
  v.x += v.y * v.z;
  v.y += v.z * v.x;
  v.z += v.x * v.y;
  v = v ^ (v >> vec3u(16u));
  v.x += v.y * v.z;
  v.y += v.z * v.x;
  v.z += v.x * v.y;
  return v;
}

fn u01(h: u32) -> f32 {
  return f32(h >> 8u) * (1.0 / 16777216.0);
}

fn cell_u(p: vec2f) -> vec2u {
  return vec2u(vec2i(floor(p)) + vec2i(32768));
}

fn hash12(p: vec2f) -> f32 {
  let h = pcg3d(vec3u(cell_u(p), 7919u));
  return u01(h.x);
}

fn hash22(p: vec2f) -> vec2f {
  let h = pcg3d(vec3u(cell_u(p), 104729u));
  return vec2f(u01(h.x), u01(h.y));
}

fn hash32(p: vec2f) -> vec3f {
  let h = pcg3d(vec3u(cell_u(p), 1299709u));
  return vec3f(u01(h.x), u01(h.y), u01(h.z));
}

fn hash11(x: f32) -> f32 {
  let h = pcg3d(vec3u(u32(i32(floor(x)) + 32768), 15485863u, 2u));
  return u01(h.x);
}

fn hash13(p: vec3f) -> f32 {
  let h = pcg3d(vec3u(vec3i(floor(p)) + vec3i(32768)));
  return u01(h.x);
}

fn hash33(p: vec3f) -> vec3f {
  let h = pcg3d(vec3u(vec3i(floor(p)) + vec3i(32768)) ^ vec3u(0x9e3779b9u));
  return vec3f(u01(h.x), u01(h.y), u01(h.z));
}

// Value noise, 0..1, quintic fade.
fn vnoise(p: vec2f) -> f32 {
  let i = floor(p);
  let f = p - i;
  let u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  let a = hash12(i);
  let b = hash12(i + vec2f(1.0, 0.0));
  let c = hash12(i + vec2f(0.0, 1.0));
  let d = hash12(i + vec2f(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

fn grad2(i: vec2f, f: vec2f) -> f32 {
  let a = hash12(i) * TAU;
  return dot(vec2f(cos(a), sin(a)), f);
}

// Gradient noise, about -0.7..0.7, quintic fade.
fn gnoise(p: vec2f) -> f32 {
  let i = floor(p);
  let f = p - i;
  let u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  let a = grad2(i, f);
  let b = grad2(i + vec2f(1.0, 0.0), f - vec2f(1.0, 0.0));
  let c = grad2(i + vec2f(0.0, 1.0), f - vec2f(0.0, 1.0));
  let d = grad2(i + vec2f(1.0, 1.0), f - vec2f(1.0, 1.0));
  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

fn grad3(i: vec3f, f: vec3f) -> f32 {
  let g = hash33(i) * 2.0 - 1.0;
  return dot(normalize(g + vec3f(0.0001, 0.0, 0.0)), f);
}

// 3D gradient noise (the third axis is usually time), about -0.8..0.8.
fn gnoise3(p: vec3f) -> f32 {
  let i = floor(p);
  let f = p - i;
  let u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  let n000 = grad3(i, f);
  let n100 = grad3(i + vec3f(1.0, 0.0, 0.0), f - vec3f(1.0, 0.0, 0.0));
  let n010 = grad3(i + vec3f(0.0, 1.0, 0.0), f - vec3f(0.0, 1.0, 0.0));
  let n110 = grad3(i + vec3f(1.0, 1.0, 0.0), f - vec3f(1.0, 1.0, 0.0));
  let n001 = grad3(i + vec3f(0.0, 0.0, 1.0), f - vec3f(0.0, 0.0, 1.0));
  let n101 = grad3(i + vec3f(1.0, 0.0, 1.0), f - vec3f(1.0, 0.0, 1.0));
  let n011 = grad3(i + vec3f(0.0, 1.0, 1.0), f - vec3f(0.0, 1.0, 1.0));
  let n111 = grad3(i + vec3f(1.0, 1.0, 1.0), f - vec3f(1.0, 1.0, 1.0));
  let x00 = mix(n000, n100, u.x);
  let x10 = mix(n010, n110, u.x);
  let x01 = mix(n001, n101, u.x);
  let x11 = mix(n011, n111, u.x);
  return mix(mix(x00, x10, u.y), mix(x01, x11, u.y), u.z);
}

// Fractal sum of gradient noise, about -1..1.
fn fbm(p0: vec2f, octaves: i32) -> f32 {
  var p = p0;
  var a = 0.5;
  var s = 0.0;
  for (var i = 0; i < octaves; i++) {
    s += a * gnoise(p);
    p = vec2f(p.x * 1.6 + p.y * 1.2, p.y * 1.6 - p.x * 1.2) + vec2f(17.13, 9.71);
    a *= 0.5;
  }
  return s * 1.4;
}

fn rot2(p: vec2f, a: f32) -> vec2f {
  let c = cos(a);
  let s = sin(a);
  return vec2f(c * p.x - s * p.y, s * p.x + c * p.y);
}

// Centred, aspect-correct coordinates: y up, the short side spans -0.5..0.5.
fn aspect_uv(px: vec2f) -> vec2f {
  let r = frame.resolution;
  let m = min(r.x, r.y);
  return vec2f(px.x - 0.5 * r.x, 0.5 * r.y - px.y) / m;
}

fn srgb_to_linear(c: vec3f) -> vec3f {
  let lo = c / 12.92;
  let hi = pow((max(c, vec3f(0.0)) + 0.055) / 1.055, vec3f(2.4));
  return select(hi, lo, c <= vec3f(0.04045));
}

fn linear_to_srgb(c: vec3f) -> vec3f {
  let x = max(c, vec3f(0.0));
  let lo = x * 12.92;
  let hi = 1.055 * pow(x, vec3f(1.0 / 2.4)) - 0.055;
  return select(hi, lo, x <= vec3f(0.0031308));
}

fn linear_to_oklab(c: vec3f) -> vec3f {
  let l = 0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b;
  let m = 0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b;
  let s = 0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b;
  let l_ = pow(max(l, 0.0), 1.0 / 3.0);
  let m_ = pow(max(m, 0.0), 1.0 / 3.0);
  let s_ = pow(max(s, 0.0), 1.0 / 3.0);
  return vec3f(
    0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_,
    1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_,
    0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_);
}

fn oklab_to_linear(c: vec3f) -> vec3f {
  let l_ = c.x + 0.3963377774 * c.y + 0.2158037573 * c.z;
  let m_ = c.x - 0.1055613458 * c.y - 0.0638541728 * c.z;
  let s_ = c.x - 0.0894841775 * c.y - 1.2914855480 * c.z;
  let l = l_ * l_ * l_;
  let m = m_ * m_ * m_;
  let s = s_ * s_ * s_;
  return vec3f(
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s);
}

fn srgb_to_oklab(c: vec3f) -> vec3f {
  return linear_to_oklab(srgb_to_linear(c));
}

fn oklab_to_srgb(c: vec3f) -> vec3f {
  return linear_to_srgb(oklab_to_linear(c));
}

// Perceptual blend of two sRGB colours.
fn mix_oklab(a: vec3f, b: vec3f, t: f32) -> vec3f {
  return oklab_to_srgb(mix(srgb_to_oklab(a), srgb_to_oklab(b), t));
}

// Inigo Quilez's cosine palette.
fn palette(t: f32, a: vec3f, b: vec3f, c: vec3f, d: vec3f) -> vec3f {
  return a + b * cos(TAU * (c * t + d));
}

fn luma(c: vec3f) -> f32 {
  return dot(c, vec3f(0.2126, 0.7152, 0.0722));
}

// Jimenez's interleaved gradient noise, 0..1, per device pixel.
fn ign(px: vec2f) -> f32 {
  let p = floor(px);
  return fract(52.9829189 * fract(0.06711056 * p.x + 0.00583715 * p.y));
}

fn bayer2(p: vec2u) -> u32 {
  let x = p.x & 1u;
  let y = p.y & 1u;
  return ((x ^ y) << 1u) | y;
}

// Ordered-dither thresholds in 0..1.
fn bayer4(px: vec2f) -> f32 {
  let p = vec2u(floor(px));
  let v = bayer2(p) * 4u + bayer2(p >> vec2u(1u));
  return (f32(v) + 0.5) / 16.0;
}

fn bayer8(px: vec2f) -> f32 {
  let p = vec2u(floor(px));
  let v = bayer2(p) * 16u + bayer2(p >> vec2u(1u)) * 4u + bayer2(p >> vec2u(2u));
  return (f32(v) + 0.5) / 64.0;
}

// Signed film grain from the pixel grid (does not swim when the box scales).
fn grain(px: vec2f, amount: f32) -> f32 {
  let h = pcg3d(vec3u(vec2u(floor(px)), u32(frame.seed) + 77u));
  return (u01(h.x) + u01(h.y) - 1.0) * amount;
}

fn sd_round_box(p: vec2f, b: vec2f, r: f32) -> f32 {
  let q = abs(p) - b + r;
  return length(max(q, vec2f(0.0))) + min(max(q.x, q.y), 0.0) - r;
}
// @name Hemorphic 3D Clay Surface
// @about Physically-inspired matte pastel 3D SDF claymorphism shader (raised pillow & concave inset).
// @tags claymorphism, sdf, pbr, hemorphic

struct Params {
  albedo_r: f32,
  albedo_g: f32,
  albedo_b: f32,
  corner_radius: f32,
  bevel_depth: f32,
  inset_mode: f32,
  light_azimuth: f32,
  light_elevation: f32,
  roughness: f32,
  subsurface: f32,
  grain_strength: f32,
  is_dark: f32,
}

fn sd_rounded_box(p: vec2f, b: vec2f, r: f32) -> f32 {
  let q = abs(p) - b + vec2f(r, r);
  return min(max(q.x, q.y), 0.0) + length(max(q, vec2f(0.0, 0.0))) - r;
}

fn shade(uv: vec2f, px: vec2f) -> vec4f {
  let res = max(frame.resolution, vec2f(1.0, 1.0));
  let half_size = res * 0.5;
  let p = px - half_size;
  let min_dim = min(res.x, res.y);
  let r = clamp(params.corner_radius, 1.0, min_dim * 0.5);

  let d = sd_rounded_box(p, half_size, r);
  let aa = 0.6 / max(frame.dpr, 1.0);
  if (d > aa + 0.5) {
    return vec4f(0.0, 0.0, 0.0, 0.0);
  }

  let eps = 0.5;
  let gx = sd_rounded_box(p + vec2f(eps, 0.0), half_size, r) - sd_rounded_box(p - vec2f(eps, 0.0), half_size, r);
  let gy = sd_rounded_box(p + vec2f(0.0, eps), half_size, r) - sd_rounded_box(p - vec2f(0.0, eps), half_size, r);
  let grad_len = max(length(vec2f(gx, gy)), 0.0001);
  let grad = vec2f(gx, gy) / grad_len;

  let bevel_px = max(min_dim * clamp(params.bevel_depth, 0.05, 0.48), 6.0);
  let edge_t = clamp((-min(d, 0.0)) / bevel_px, 0.0, 1.0);
  let dome_slope = (1.0 - edge_t) * (1.0 - edge_t);
  let polarity = select(1.0, -1.0, params.inset_mode > 0.5);

  let micro_x = (vnoise(px * 0.42) - 0.5) * params.grain_strength * 2.4;
  let micro_y = (vnoise(px * 0.42 + vec2f(17.3, 31.7)) - 0.5) * params.grain_strength * 2.4;

  let tilt_strength = select(0.92, 0.78, params.inset_mode > 0.5);
  let nx = grad.x * dome_slope * polarity * tilt_strength + micro_x;
  let ny = grad.y * dome_slope * polarity * tilt_strength + micro_y;
  let nz = sqrt(max(1.0 - clamp(nx * nx + ny * ny, 0.0, 0.96), 0.04));
  let n = normalize(vec3f(nx, ny, nz));

  let cos_el = cos(params.light_elevation);
  let l_dir = normalize(vec3f(
    cos(params.light_azimuth) * cos_el,
    sin(params.light_azimuth) * cos_el,
    sin(params.light_elevation)
  ));
  let v_dir = vec3f(0.0, 0.0, 1.0);
  let h_dir = normalize(l_dir + v_dir);

  let albedo = srgb_to_linear(vec3f(params.albedo_r, params.albedo_g, params.albedo_b));

  // Oren-Nayar inspired wrapped matte diffuse so pastel clay looks soft and powdery.
  let ndl = dot(n, l_dir);
  let wrap = 0.28 + 0.22 * params.subsurface;
  let diff_wrap = clamp((ndl + wrap) / (1.0 + wrap), 0.0, 1.0);
  let rough_sq = params.roughness * params.roughness;
  let on_a = 1.0 - 0.35 * (rough_sq / (rough_sq + 0.33));
  let diffuse = diff_wrap * on_a;

  // Hemisphere ambient sky/ground fill tailored for Day vs Night.
  let sky_t = clamp(0.5 - n.y * 0.35 + n.z * 0.15, 0.0, 1.0);
  let day_sky = vec3f(1.04, 1.02, 0.99);
  let day_ground = vec3f(0.84, 0.77, 0.70);
  let night_sky = vec3f(0.96, 0.92, 1.02);
  let night_ground = vec3f(0.32, 0.26, 0.34);
  let hemi_sky = mix(day_sky, night_sky, params.is_dark);
  let hemi_ground = mix(day_ground, night_ground, params.is_dark);
  let hemi = mix(hemi_ground, hemi_sky, sky_t);

  // Subtle subsurface rim warmth on raised curves.
  let rim_factor = pow(1.0 - clamp(n.z, 0.0, 1.0), 1.85);
  let sss_tint = mix(vec3f(1.08, 0.98, 0.92), vec3f(0.95, 0.88, 1.02), params.is_dark);
  let sss_glow = albedo * sss_tint * rim_factor * params.subsurface * (0.35 + 0.65 * diff_wrap);

  // Restrained matte specular highlight (soft broad lobe).
  let ndh = max(dot(n, h_dir), 0.0);
  let spec_power = mix(10.0, 26.0, 1.0 - clamp(params.roughness, 0.0, 1.0));
  let spec_intensity = pow(ndh, spec_power) * mix(0.11, 0.075, params.is_dark);
  let spec_col = mix(vec3f(1.0, 0.99, 0.97), vec3f(0.94, 0.90, 0.98), params.is_dark) * spec_intensity;

  // Concave cavity ambient occlusion when inset_mode is active.
  let cavity_ao = select(
    1.0 - dome_slope * mix(0.06, 0.14, params.is_dark),
    1.0 - dome_slope * mix(0.18, 0.34, params.is_dark),
    params.inset_mode > 0.5
  );

  // Subtle stoneware micro-grain luminance variation.
  let grain_val = (vnoise(px * 0.75 + vec2f(5.1, 9.4)) - 0.5) * params.grain_strength;

  let key_weight = mix(0.46, 0.54, params.is_dark);
  let amb_weight = mix(0.64, 0.56, params.is_dark);
  let lit_linear = (albedo * (hemi * amb_weight + vec3f(diffuse * key_weight)) + sss_glow + spec_col) * cavity_ao + vec3f(grain_val);

  let out_rgb = clamp(linear_to_srgb(lit_linear), vec3f(0.0), vec3f(1.0));
  let alpha = 1.0 - smoothstep(-aa, aa, d);
  return vec4f(out_rgb, alpha);
}
// shader entry points: a fullscreen triangle, straight-alpha (shader_fs) and premultiplied
// (shader_fs_pm, for a browser canvas) outputs.
@group(0) @binding(1) var<uniform> params: Params;

@vertex
fn shader_vs(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  let p = vec2f(f32((i << 1u) & 2u), f32(i & 2u));
  return vec4f(p * 2.0 - 1.0, 0.0, 1.0);
}

@fragment
fn shader_fs(@builtin(position) pos: vec4f) -> @location(0) vec4f {
  // Keep binding 1 in WebGPU's auto layout even for a parameter-free shade.
  _ = params;
  return clamp(shade(pos.xy / frame.resolution, pos.xy), vec4f(0.0), vec4f(1.0));
}

@fragment
fn shader_fs_pm(@builtin(position) pos: vec4f) -> @location(0) vec4f {
  // Keep binding 1 in WebGPU's auto layout even for a parameter-free shade.
  _ = params;
  let c = clamp(shade(pos.xy / frame.resolution, pos.xy), vec4f(0.0), vec4f(1.0));
  return vec4f(c.rgb * c.a, c.a);
}
