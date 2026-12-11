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

    let color = vec3<f32>(abs(sin(data.time)), 0.0, abs(cos(data.time)));    
    let pixel_theta = atan2(center.y - frag_coords.y, center.x - frag_coords.x) + PI;
    let range_radians = 2.0 * PI / f32(AUDIO_RANGE);

    let inner_ring = f32(data.size.x) / 12.0;
    let outer_ring = f32(data.size.x) / 12.0 + 2.0;

    if (dist > f32(min(data.size.x, data.size.y)) / 2.0 ) {
        return vec4<f32>(color,  0.0);
    }
    if (dist >= inner_ring && dist <= outer_ring) {
        return vec4<f32>(1.0, 1.0, 1.0, 1.0);
    }
    if (dist < inner_ring) {
        return vec4<f32>(color, 0.0);
    }

    let rad_time = rad_wrap(data.time);
    
    for (var i: u32 = 0u; i < AUDIO_RANGE; i = i + 1u) {
        let theta = rad_wrap(f32(i) / f32(AUDIO_RANGE) * 2.0 * PI + rad_wrap(data.time / 5.0));
        let height = audio_data[i].magnitude * f32(data.size.x);
        let width = f32(data.size.x) / 50.0;
        let normal = vec2<f32>(-sin(theta), cos(theta)); // derivative of cost, sint
        let a = vec2<f32>(0.0, 0.0);
        let b = vec2<f32>(height * cos(theta), height * sin(theta));
        // let c = b + normal;
        let d = a + normal;

        let height_projection = project(center - frag_coords.xy, b);
        let width_projection  = project(center - frag_coords.xy, d);

        // see https://www.desmos.com/calculator/i3qgmy0yac
        if (length(width_projection ) < width &&
            length(height_projection) < height &&
            approx(rad_wrap(angle(height_projection)          ), theta) &&
            approx(rad_wrap(angle(width_projection) - PI / 2.0), theta)
        ) {
            // move on to drawing the bar
        } else {
            continue;
        }

        if (norm_dist < log(9.0 * audio_data[i].magnitude + 1.0 )) {
            return vec4<f32>(abs(sin(data.time)), 0.0, audio_data[i].magnitude, 0.9);
            // add an outline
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

fn angle(v: vec2<f32>) -> f32 {
    return atan2(v.y, v.x);
}

fn project(u: vec2<f32>, v: vec2<f32>) -> vec2<f32> {
    return (dot(u, v) / dot(v, v)) * v;
}

fn approx(a: f32, b: f32) -> bool {
    return abs(a - b) < 0.0001;
}
