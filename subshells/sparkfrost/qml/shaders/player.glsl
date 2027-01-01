// The frame of the player in the SparkFrost edition (record.frag).

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;      // px
    float come;     // 0..1
    float flip;     // 1 on the left edge of the screen: seen in a mirror
    float part;     // the song, 0..1
    float day;
    float t;
    float turned;   // how far the record has turned, radians
    float has;      // 0..1, there is a cover
    vec4 l0;        // the sound, as in Sound
    vec4 l1;
    vec4 l2;
    vec4 l3;
    vec4 accent;
    vec4 ink;
    vec4 shift;     // shift.glsl
};
layout(binding = 1) uniform sampler2D first;    // the cover
layout(binding = 2) uniform sampler2D second;   // the ice

#include "shift.glsl"
#include "engrave.glsl"

float cover(float d) { return clamp(0.5 - d, 0.0, 1.0); }
