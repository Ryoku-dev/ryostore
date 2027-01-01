// SPDX-License-Identifier: GPL-3.0-only
VARYING vec3 vWorld;
VARYING vec3 vNormal;
VARYING vec4 vColor;

void MAIN()
{
    vWorld = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    vNormal = normalize(NORMAL_MATRIX * NORMAL);
    vColor = COLOR;
    POSITION = MODELVIEWPROJECTION_MATRIX * vec4(VERTEX, 1.0);
}
