extern fn spike_add(a: i32, b: i32) -> i32;

fn main() {
    assert(spike_add(40, 2) == 42);
    print("C interop spike ok");
}
