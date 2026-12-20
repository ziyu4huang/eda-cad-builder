from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_pmos_LG_pnmos_4_cr13_1')

class subckt_cr13_2(SubCircuitFactory):
    __name__ = 'cr13_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.92u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.44u')

class subckt_lg_pnmos_4(SubCircuitFactory):
    __name__ = 'lg_pnmos_4'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='360n', w='5.76u')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='360n', w='960n')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='1.92u')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='5.76u')

class subckt_single_ended_low_voltage_cascode_pmos(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net11', 'net18', 'pmos', l='1u', w='360n')
        self.M('M6', 'net13', 'vinp', 'net11', 'net18', 'pmos', l='180n', w='2.88u')
        self.M('M5', 'net11', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')
        self.M('M1', 'voutp', 'net17', 'net20', 'gnd!', 'nmos', l='500n', w='1.92u')
        self.M('M0', 'net13', 'net17', 'net19', 'gnd!', 'nmos', l='720n', w='360n')
        self.M('M9', 'net20', 'net13', 'gnd!', 'gnd!', 'nmos', l='180n', w='360n')
        self.M('M8', 'net19', 'net13', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')

circuit.subcircuit(subckt_cr13_2())
circuit.subcircuit(subckt_lg_pnmos_4())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_pmos())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PNMOS_4', 'lg_pnmos_4', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR13_2', 'cr13_2', 'biasn', 'biasp')

