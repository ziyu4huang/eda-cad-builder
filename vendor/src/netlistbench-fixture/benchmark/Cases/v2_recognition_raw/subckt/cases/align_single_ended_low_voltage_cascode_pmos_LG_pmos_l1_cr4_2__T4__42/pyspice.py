from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_pmos_LG_pmos_l1_cr4_2')

class subckt_cr4_2(SubCircuitFactory):
    __name__ = 'cr4_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M11', 'net023', 'net024', 'vbiasn', 'gnd!', 'nmos', l='180n', w='480n')
        self.M('M8', 'net025', 'net010', 'net023', 'gnd!', 'nmos', l='130n', w='3.84u')
        self.M('M9', 'net024', 'net024', 'net023', 'gnd!', 'nmos', l='250n', w='2.88u')
        self.M('M7', 'net010', 'net010', 'net025', 'gnd!', 'nmos', l='500n', w='960n')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='1.92u')
        self.M('M0', 'vbiasp', 'net025', 'gnd!', 'gnd!', 'nmos', l='130n', w='3.84u')
        self.M('M10', 'net024', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='960n')
        self.M('M4', 'net010', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M3', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='7.68u')
        self.M('M1', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='360n')

class subckt_lg_pmos_l1(SubCircuitFactory):
    __name__ = 'lg_pmos_l1'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='7.68u')
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='2.88u')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='480n')

class subckt_single_ended_low_voltage_cascode_pmos(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net11', 'net18', 'pmos', l='250n', w='5.76u')
        self.M('M6', 'net13', 'vinp', 'net11', 'net18', 'pmos', l='500n', w='1.44u')
        self.M('M5', 'net11', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')
        self.M('M1', 'voutp', 'net17', 'net20', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M0', 'net13', 'net17', 'net19', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M9', 'net20', 'net13', 'gnd!', 'gnd!', 'nmos', l='130n', w='2.88u')
        self.M('M8', 'net19', 'net13', 'gnd!', 'gnd!', 'nmos', l='720n', w='5.76u')

circuit.subcircuit(subckt_cr4_2())
circuit.subcircuit(subckt_lg_pmos_l1())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_pmos())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PMOS_L1', 'lg_pmos_l1', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR4_2', 'cr4_2', 'biasn', 'biasp')

