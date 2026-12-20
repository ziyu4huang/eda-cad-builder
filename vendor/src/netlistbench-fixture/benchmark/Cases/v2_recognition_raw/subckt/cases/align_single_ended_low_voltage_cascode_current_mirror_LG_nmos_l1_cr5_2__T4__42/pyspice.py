from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_l1_cr5_2')

class subckt_cr5_2(SubCircuitFactory):
    __name__ = 'cr5_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M5', 'net014', 'net014', 'gnd!', 'gnd!', 'nmos', l='180n', w='3.84u')
        self.M('M4', 'net15', 'net014', 'gnd!', 'gnd!', 'nmos', l='180n', w='5.76u')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M6', 'net014', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='3.84u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='360n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='2.88u')

class subckt_single_ended_low_voltage_cascode_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_current_mirror'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net13', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M0', 'net11', 'vinn', 'net13', 'gnd!', 'nmos', l='360n', w='480n')
        self.M('M4', 'net13', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='7.68u')
        self.M('M6', 'net11', 'net18', 'net19', 'vdd!', 'pmos', l='250n', w='5.76u')
        self.M('M5', 'voutp', 'net18', 'net20', 'vdd!', 'pmos', l='360n', w='1.92u')
        self.M('M1', 'net20', 'net11', 'vdd!', 'vdd!', 'pmos', l='1u', w='7.68u')
        self.M('M2', 'net19', 'net11', 'vdd!', 'vdd!', 'pmos', l='1u', w='960n')

circuit.subcircuit(subckt_cr5_2())
circuit.subcircuit(subckt_lg_nmos_l1())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_current_mirror())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_current_mirror', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR5_2', 'cr5_2', 'biasn', 'vbiasp')

