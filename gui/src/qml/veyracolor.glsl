// Colour pipeline ported from Veyra-NRVideo (GPL-3.0-only), Copyright (c) 2026
// Likely7 and Veyra contributors: ColorGradeTables.cpp, ColorGrade.hlsli and
// ColorDetail*.hlsl. Preset: EV +1, contrast 6, highlights -12, shadows 18,
// whites 4, blacks -2, temperature 0, tint 0, vibrance 50, saturation 8,
// texture 100, clarity 0, dehaze 100.

//!HOOK MAIN
//!BIND HOOKED
//!SAVE VGRADED
//!COMPONENTS 4
//!DESC Veyra colour: grade
float eotf1(float v) {
#if __PQ__
    float p = pow(max(v, 0.0), 1.0 / 78.84375);
    return pow(max(p - 0.8359375, 0.0) / max(18.8515625 - 18.6875 * p, 1e-6), 1.0 / 0.1593017578125) * (10000.0 / 203.0);
#else
    return v <= 0.04045 ? max(v, 0.0) / 12.92 : pow((v + 0.055) / 1.055, 2.4);
#endif
}
float oetf1(float l) {
#if __PQ__
    float p = pow(clamp(l * 203.0 / 10000.0, 0.0, 1.0), 0.1593017578125);
    return pow((0.8359375 + 18.8515625 * p) / (1.0 + 18.6875 * p), 78.84375);
#else
    return l <= 0.0031308 ? max(l, 0.0) * 12.92 : 1.055 * pow(l, 1.0 / 2.4) - 0.055;
#endif
}
float tone(float e) {
    float t = e;
    t += -0.12 * 0.25 * smoothstep(0.5, 1.0, t);
    t +=  0.18 * 0.25 * (1.0 - smoothstep(0.0, 0.5, t));
    t +=  0.04 * 0.20 * pow(clamp(t, 0.0, 1.0), 3.0);
    t += -0.02 * 0.20 * pow(1.0 - clamp(t, 0.0, 1.0), 3.0);
    t = 0.5 + (t - 0.5) * (1.0 + 0.06 * 0.75);
    return clamp(t, 0.0, 1.0);
}
vec4 hook() {
    vec4 src = HOOKED_tex(HOOKED_pos);
    vec3 c = vec3(eotf1(src.r), eotf1(src.g), eotf1(src.b)) * 2.0;
    for (int i = 0; i < 3; i++) {
        float e = log2(max(c[i], 1e-5) / 0.18) / 10.0 + 0.5;
        if (e >= 0.0 && e <= 1.0)
            c[i] = 0.18 * exp2((tone(e) - 0.5) * 10.0);
    }
    float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
    float maxc = max(c.r, max(c.g, c.b));
    float minc = min(c.r, min(c.g, c.b));
    float sat = clamp((maxc - minc) / max(maxc, 1e-5), 0.0, 1.0);
    c = mix(vec3(luma), c, 1.0 + 0.08 + 0.50 * (1.0 - sat));
    return vec4(c, src.a);
}

//!HOOK MAIN
//!BIND VGRADED
//!SAVE VLOW
//!WIDTH VGRADED.w VGRADED.h / 135 *
//!HEIGHT 135
//!COMPONENTS 4
//!DESC Veyra colour: dark channel
vec4 hook() {
    float block = VGRADED_size.y / 135.0;
    float m = 1e9;
    for (int y = 0; y < 4; y++)
        for (int x = 0; x < 4; x++) {
            vec2 off = (vec2(x, y) - 1.5) * block / 4.0;
            vec3 c = max(VGRADED_tex(VGRADED_pos + off * VGRADED_pt).rgb, 0.0);
            m = min(m, min(c.r, min(c.g, c.b)));
        }
    return vec4(m, 0.0, 0.0, 1.0);
}

//!HOOK MAIN
//!BIND VLOW
//!SAVE VBLURH
//!WIDTH VLOW.w
//!HEIGHT VLOW.h
//!COMPONENTS 4
//!DESC Veyra colour: blur h
vec4 hook() {
    float w[5] = float[](0.1974, 0.1747, 0.1210, 0.0656, 0.0278);
    vec4 sum = VLOW_tex(VLOW_pos) * w[0];
    float total = w[0];
    for (int i = 1; i < 5; i++) {
        vec2 o = vec2(1.0, 0.0) * float(i) * VLOW_pt;
        sum += (VLOW_tex(VLOW_pos + o) + VLOW_tex(VLOW_pos - o)) * w[i];
        total += 2.0 * w[i];
    }
    return sum / total;
}

//!HOOK MAIN
//!BIND VBLURH
//!SAVE VBASE
//!WIDTH VBLURH.w
//!HEIGHT VBLURH.h
//!COMPONENTS 4
//!DESC Veyra colour: blur v
vec4 hook() {
    float w[5] = float[](0.1974, 0.1747, 0.1210, 0.0656, 0.0278);
    vec4 sum = VBLURH_tex(VBLURH_pos) * w[0];
    float total = w[0];
    for (int i = 1; i < 5; i++) {
        vec2 o = vec2(0.0, 1.0) * float(i) * VBLURH_pt;
        sum += (VBLURH_tex(VBLURH_pos + o) + VBLURH_tex(VBLURH_pos - o)) * w[i];
        total += 2.0 * w[i];
    }
    return sum / total;
}

//!HOOK MAIN
//!BIND HOOKED
//!BIND VGRADED
//!BIND VBASE
//!DESC Veyra colour: texture and dehaze
float eotf1(float v) {
#if __PQ__
    float p = pow(max(v, 0.0), 1.0 / 78.84375);
    return pow(max(p - 0.8359375, 0.0) / max(18.8515625 - 18.6875 * p, 1e-6), 1.0 / 0.1593017578125) * (10000.0 / 203.0);
#else
    return v <= 0.04045 ? max(v, 0.0) / 12.92 : pow((v + 0.055) / 1.055, 2.4);
#endif
}
float oetf1(float l) {
#if __PQ__
    float p = pow(clamp(l * 203.0 / 10000.0, 0.0, 1.0), 0.1593017578125);
    return pow((0.8359375 + 18.8515625 * p) / (1.0 + 18.6875 * p), 78.84375);
#else
    return l <= 0.0031308 ? max(l, 0.0) * 12.92 : 1.055 * pow(l, 1.0 / 2.4) - 0.055;
#endif
}
float logluma(vec3 c) {
    return log2(max(dot(max(c, 0.0), vec3(0.2126, 0.7152, 0.0722)), 1e-4));
}
vec4 hook() {
    vec4 src = VGRADED_tex(VGRADED_pos);
    vec3 c = src.rgb;
    float r = 2.0 * max(1.0, floor((VGRADED_size.y + 540.0) / 1080.0));
    float ring = 0.0;
    for (int y = -1; y <= 1; y++)
        for (int x = -1; x <= 1; x++)
            if (x != 0 || y != 0)
                ring += logluma(VGRADED_tex(VGRADED_pos + vec2(x, y) * r * VGRADED_pt).rgb);
    c *= exp2(clamp(0.9 * (logluma(c) - ring / 8.0), -1.5, 1.5));
    float own = min(c.r, min(c.g, c.b));
    float v = min(0.9 * clamp(VBASE_tex(VBASE_pos).r, 0.0, 1.0) + 0.03, 0.5 * max(own, 0.0));
    vec3 clipped = min(c, vec3(1.0));
    c = (clipped - v) / (1.0 - v) + (c - clipped);
    c = max(c, 0.0);
    return vec4(oetf1(c.r), oetf1(c.g), oetf1(c.b), src.a);
}
