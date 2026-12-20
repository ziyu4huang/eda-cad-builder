// MVP spec:16-bit MAC(wrap-around)——spec → GDS 全鏈的設計入口。
// XLS DSLX 語意:uN 算術 wrap(硬體慣例);TB 黃金值 = (a*b+c) mod 2^16。
fn mac16(a: u16, b: u16, c: u16) -> u16 {
    a * b + c
}

#[test]
fn mac16_zero_test() {
    assert_eq(mac16(u16:0, u16:5, u16:7), u16:7);
}

#[test]
fn mac16_basic_test() {
    assert_eq(mac16(u16:2, u16:3, u16:4), u16:10);
}
