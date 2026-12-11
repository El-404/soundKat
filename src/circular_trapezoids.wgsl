struct uniforms {
    size: vec2<u32>,
    time: f32
};

struct audio_uniform {
    magnitude: f32
};
const PI = radians(180.0);

const AUDIO_RANGE: u32 = 18u;

@group(0) @binding(0) var<uniform> data: uniforms;
@group(0) @binding(1) var<storage, read> audio_data: array<audio_uniform, AUDIO_RANGE>;


@vertex
fn vs_main(
    @builtin(vertex_index) in_vertex_index: u32,
) -> @builtin(position) vec4<f32> {
    let x = f32(data.size.x) / 2.0;
    let y = f32(data.size.y) / 2.0;

    var positions = array<vec2<f32>, 6>(
        vec2<f32>(-1.0, -1.0),
        vec2<f32>( 1.0, -1.0),
        vec2<f32>(-1.0,  1.0),
        vec2<f32>(-1.0,  1.0),
        vec2<f32>( 1.0, -1.0),
        vec2<f32>( 1.0,  1.0),
    );

    let p = positions[in_vertex_index];
    return vec4<f32>(p, 0.0, 1.0);
}

@fragment
fn fs_main(@builtin(position) frag_coords: vec4<f32>) -> @location(0) vec4<f32> {
    let center = vec2<f32>(data.size.xy) / 2.0;
    let dist = sqrt(pow(center.x - frag_coords.x, 2.0) + pow(center.y - frag_coords.y, 2.0));
    let norm_dist = dist / (sqrt(pow(f32(data.size.x) / 2.0, 2.0) + pow(f32(data.size.y) / 2.0, 2.0)));
    
    let pixel_theta = atan2(center.y - frag_coords.y, center.x - frag_coords.x) + PI;
    let range_radians = 2.0 * PI / f32(AUDIO_RANGE);

    if (dist < 25 || dist > f32(min(data.size.x, data.size.y)) / 2.0 ) {
        return vec4<f32>(1.0, 0.0, 0.0, 0.0);
    }
    if (dist >= 25 && dist <= 27) {
        return vec4<f32>(1.0, 1.0, 1.0, 1.0);
    }

    let rad_time = rad_wrap(data.time);
    
    for (var i: u32 = 0u; i < AUDIO_RANGE; i = i + 1u) {
        let theta = rad_wrap(f32(i) / f32(AUDIO_RANGE) * 2.0 * PI + rad_time);

        if (pixel_theta >= theta && pixel_theta < theta + range_radians) {
        
        } else {
            continue;
        }

        if (norm_dist * 1.25 <= audio_data[i].magnitude) {
            let color = audio_data[i].magnitude;
            return vec4<f32>(cos(data.time), color, sin(data.time), 0.75);
        }
    }
    return vec4<f32>(0.0, 0.0, 1.0, 0.0);
}


fn rad_wrap(val: f32) -> f32 {
    var res = val;
    while (res < 0 || res > 2 * PI) {
        if (res < 0) {
            res = res + 2 * PI;
        } else {
            res = res - 2 * PI;
        }
    }
    return res;
}
