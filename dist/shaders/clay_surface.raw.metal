#include <metal_stdlib>
using namespace metal;

struct alignas(16) Frame {
  float2 resolution;
  float time;
  float dpr;
  float2 pointer;
  float seed;
  float pad0;
};
static_assert(sizeof(Frame) == 32, "");

struct alignas(16) Params {
  float f_0;
  float f_1;
  float f_2;
  float f_3;
  float f_4;
  float f_5;
  float f_6;
  float f_7;
  float f_8;
  float f_9;
  float f_10;
  float f_11;
};
static_assert(__builtin_offsetof(Params, f_0) == 0, "");
static_assert(__builtin_offsetof(Params, f_1) == 4, "");
static_assert(__builtin_offsetof(Params, f_2) == 8, "");
static_assert(__builtin_offsetof(Params, f_3) == 12, "");
static_assert(__builtin_offsetof(Params, f_4) == 16, "");
static_assert(__builtin_offsetof(Params, f_5) == 20, "");
static_assert(__builtin_offsetof(Params, f_6) == 24, "");
static_assert(__builtin_offsetof(Params, f_7) == 28, "");
static_assert(__builtin_offsetof(Params, f_8) == 32, "");
static_assert(__builtin_offsetof(Params, f_9) == 36, "");
static_assert(__builtin_offsetof(Params, f_10) == 40, "");
static_assert(__builtin_offsetof(Params, f_11) == 44, "");
static_assert(sizeof(Params) == 48, "");

static inline __attribute__((unused)) int _s_add(int a, int b) { return as_type<int>(as_type<uint>(a) + as_type<uint>(b)); }
#define _SW(V, U) static inline __attribute__((unused)) V _s_add(V a, V b){return as_type<V>(as_type<U>(a) + as_type<U>(b));} static inline __attribute__((unused)) V _s_add(V a, int b){return _s_add(a,V(b));} static inline __attribute__((unused)) V _s_add(int a, V b){return _s_add(V(a),b);}
_SW(int2, uint2) _SW(int3, uint3) _SW(int4, uint4)
#undef _SW

static inline __attribute__((unused)) float _s_len(float x) { return abs(x); }
template<typename T> static inline auto _s_len(T x) -> decltype(length(x)) { return length(x); }

static inline __attribute__((unused)) int _s_i32(float x) { return isnan(x) ? 0 : (x >= 2147483648.0f ? 0x7fffff80 : (x <= -2147483648.0f ? (-2147483647 - 1) : int(x))); }
static inline __attribute__((unused)) int2 _s_i32(float2 x) { return int2(_s_i32(x.x), _s_i32(x.y)); }
static inline __attribute__((unused)) int3 _s_i32(float3 x) { return int3(_s_i32(x.x), _s_i32(x.y), _s_i32(x.z)); }
static inline __attribute__((unused)) int4 _s_i32(float4 x) { return int4(_s_i32(x.x), _s_i32(x.y), _s_i32(x.z), _s_i32(x.w)); }

static uint3 _sf_0(uint3 v0);
static float _sf_1(uint v0);
static uint2 _sf_2(float2 v0);
static float _sf_3(float2 v0);
static float _sf_9(float2 v0);
static float3 _sf_17(float3 v0);
static float3 _sf_18(float3 v0);
static float _sf_32(float2 v0, float2 v1, float v2);
static float4 _sf_33(float2 v0, float2 v1, constant Frame &_f, constant Params &_p);

static uint3 _sf_0(uint3 v0) {
  uint3 v1 = (v0 * 1664525u) + 1013904223u;
  v1.x += v1.y * v1.z;
  v1.y += v1.z * v1.x;
  v1.z += v1.x * v1.y;
  v1 = v1 ^ (v1 >> (uint3(16u) & 31u));
  v1.x += v1.y * v1.z;
  v1.y += v1.z * v1.x;
  v1.z += v1.x * v1.y;
  return v1;
}

static float _sf_1(uint v0) {
  return float(v0 >> (8u & 31u)) * 5.960464477539063e-8f;
}

static uint2 _sf_2(float2 v0) {
  return uint2(_s_add(_s_i32(floor(v0)), int2(32768)));
}

static float _sf_3(float2 v0) {
  uint3 v1 = _sf_0(uint3(_sf_2(v0), 7919u));
  return _sf_1(v1.x);
}

static float _sf_9(float2 v0) {
  float2 v1 = floor(v0);
  float2 v2 = v0 - v1;
  float2 v3 = ((v2 * v2) * v2) * ((v2 * ((v2 * 6.0f) - 15.0f)) + 10.0f);
  float v4 = _sf_3(v1);
  float v5 = _sf_3(v1 + float2(1.0f, 0.0f));
  float v6 = _sf_3(v1 + float2(0.0f, 1.0f));
  float v7 = _sf_3(v1 + float2(1.0f, 1.0f));
  return mix(mix(v4, v5, v3.x), mix(v6, v7, v3.x), v3.y);
}

static float3 _sf_17(float3 v0) {
  float3 v1 = v0 / 12.920000076293945f;
  float3 v2 = pow((max(v0, float3(0.0f)) + 0.054999999701976776f) / 1.0549999475479126f, float3(2.4000000953674316f));
  return select(v2, v1, v0 <= float3(0.040449999272823334f));
}

static float3 _sf_18(float3 v0) {
  float3 v1 = max(v0, float3(0.0f));
  float3 v2 = v1 * 12.920000076293945f;
  float3 v3 = (1.0549999475479126f * pow(v1, float3(0.4166666567325592f))) - 0.054999999701976776f;
  return select(v3, v2, v1 <= float3(0.0031308000907301903f));
}

static float _sf_32(float2 v0, float2 v1, float v2) {
  float2 v3 = (abs(v0) - v1) + float2(v2, v2);
  return (min(max(v3.x, v3.y), 0.0f) + _s_len(max(v3, float2(0.0f, 0.0f)))) - v2;
}

static float4 _sf_33(float2 v0, float2 v1, constant Frame &_f, constant Params &_p) {
  float2 v2 = max(_f.resolution, float2(1.0f, 1.0f));
  float2 v3 = v2 * 0.5f;
  float2 v4 = v1 - v3;
  float v5 = min(v2.x, v2.y);
  float v6 = clamp(_p.f_3, 1.0f, v5 * 0.5f);
  float v7 = _sf_32(v4, v3, v6);
  float v8 = 0.6000000238418579f / max(_f.dpr, 1.0f);
  if (v7 > (v8 + 0.5f)) {
  return float4(0.0f, 0.0f, 0.0f, 0.0f);
}
  float v9 = 0.5f;
  float v10 = _sf_32(v4 + float2(v9, 0.0f), v3, v6) - _sf_32(v4 - float2(v9, 0.0f), v3, v6);
  float v11 = _sf_32(v4 + float2(0.0f, v9), v3, v6) - _sf_32(v4 - float2(0.0f, v9), v3, v6);
  float v12 = max(_s_len(float2(v10, v11)), 9.999999747378752e-5f);
  float2 v13 = float2(v10, v11) / v12;
  float v14 = max(v5 * clamp(_p.f_4, 0.05000000074505806f, 0.47999998927116394f), 6.0f);
  float v15 = clamp((-min(v7, 0.0f)) / v14, 0.0f, 1.0f);
  float v16 = (1.0f - v15) * (1.0f - v15);
  float v17 = select(1.0f, (-1.0f), _p.f_5 > 0.5f);
  float v18 = ((_sf_9(v1 * 0.41999998688697815f) - 0.5f) * _p.f_10) * 2.4000000953674316f;
  float v19 = ((_sf_9((v1 * 0.41999998688697815f) + float2(17.299999237060547f, 31.700000762939453f)) - 0.5f) * _p.f_10) * 2.4000000953674316f;
  float v20 = select(0.9200000166893005f, 0.7799999713897705f, _p.f_5 > 0.5f);
  float v21 = (((v13.x * v16) * v17) * v20) + v18;
  float v22 = (((v13.y * v16) * v17) * v20) + v19;
  float v23 = sqrt(max(1.0f - clamp((v21 * v21) + (v22 * v22), 0.0f, 0.9599999785423279f), 0.03999999910593033f));
  float3 v24 = normalize(float3(v21, v22, v23));
  float v25 = cos(_p.f_7);
  float3 v26 = normalize(float3(cos(_p.f_6) * v25, sin(_p.f_6) * v25, sin(_p.f_7)));
  float3 v27 = float3(0.0f, 0.0f, 1.0f);
  float3 v28 = normalize(v26 + v27);
  float3 v29 = _sf_17(float3(_p.f_0, _p.f_1, _p.f_2));
  float v30 = dot(v24, v26);
  float v31 = 0.2800000011920929f + (0.2199999988079071f * _p.f_9);
  float v32 = clamp((v30 + v31) / (1.0f + v31), 0.0f, 1.0f);
  float v33 = _p.f_8 * _p.f_8;
  float v34 = 1.0f - (0.3499999940395355f * (v33 / (v33 + 0.33000001311302185f)));
  float v35 = v32 * v34;
  float v36 = clamp((0.5f - (v24.y * 0.3499999940395355f)) + (v24.z * 0.15000000596046448f), 0.0f, 1.0f);
  float3 v37 = float3(1.0399999618530273f, 1.0199999809265137f, 0.9900000095367432f);
  float3 v38 = float3(0.8399999737739563f, 0.7699999809265137f, 0.699999988079071f);
  float3 v39 = float3(0.9599999785423279f, 0.9200000166893005f, 1.0199999809265137f);
  float3 v40 = float3(0.3199999928474426f, 0.25999999046325684f, 0.3400000035762787f);
  float3 v41 = mix(v37, v39, _p.f_11);
  float3 v42 = mix(v38, v40, _p.f_11);
  float3 v43 = mix(v42, v41, v36);
  float v44 = pow(1.0f - clamp(v24.z, 0.0f, 1.0f), 1.850000023841858f);
  float3 v45 = mix(float3(1.0800000429153442f, 0.9800000190734863f, 0.9200000166893005f), float3(0.949999988079071f, 0.8799999952316284f, 1.0199999809265137f), _p.f_11);
  float3 v46 = (((v29 * v45) * v44) * _p.f_9) * (0.3499999940395355f + (0.6499999761581421f * v32));
  float v47 = max(dot(v24, v28), 0.0f);
  float v48 = mix(10.0f, 26.0f, 1.0f - clamp(_p.f_8, 0.0f, 1.0f));
  float v49 = pow(v47, v48) * mix(0.10999999940395355f, 0.07500000298023224f, _p.f_11);
  float3 v50 = mix(float3(1.0f, 0.9900000095367432f, 0.9700000286102295f), float3(0.9399999976158142f, 0.8999999761581421f, 0.9800000190734863f), _p.f_11) * v49;
  float v51 = select(1.0f - (v16 * mix(0.05999999865889549f, 0.14000000059604645f, _p.f_11)), 1.0f - (v16 * mix(0.18000000715255737f, 0.3400000035762787f, _p.f_11)), _p.f_5 > 0.5f);
  float v52 = (_sf_9((v1 * 0.75f) + float2(5.099999904632568f, 9.399999618530273f)) - 0.5f) * _p.f_10;
  float v53 = mix(0.46000000834465027f, 0.5400000214576721f, _p.f_11);
  float v54 = mix(0.6399999856948853f, 0.5600000023841858f, _p.f_11);
  float3 v55 = ((((v29 * ((v43 * v54) + float3(v35 * v53))) + v46) + v50) * v51) + float3(v52);
  float3 v56 = clamp(_sf_18(v55), float3(0.0f), float3(1.0f));
  float v57 = 1.0f - smoothstep((-v8), v8, v7);
  return float4(v56, v57);
}


vertex float4 shader_vs(uint i [[vertex_id]]) {
  float2 p = float2(float((i << 1u) & 2u), float(i & 2u));
  return float4(p * 2.0f - 1.0f, 0.0f, 1.0f);
}

fragment float4 shader_fs(float4 pos [[position]], constant Frame &_f [[buffer(0)]], constant Params &_p [[buffer(1)]]) {
  return clamp(_sf_33(pos.xy / _f.resolution, pos.xy, _f, _p), float4(0.0f), float4(1.0f));
}

fragment float4 shader_fs_pm(float4 pos [[position]], constant Frame &_f [[buffer(0)]], constant Params &_p [[buffer(1)]]) {
  float4 c = clamp(_sf_33(pos.xy / _f.resolution, pos.xy, _f, _p), float4(0.0f), float4(1.0f));
  return float4(c.rgb * c.a, c.a);
}
