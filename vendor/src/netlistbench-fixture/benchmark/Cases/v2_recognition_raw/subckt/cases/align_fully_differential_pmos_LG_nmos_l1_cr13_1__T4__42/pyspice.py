from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_pmos_LG_nmos_l1_cr13_1')

class subckt_cr13_2(SubCircuitFactory):
    __name__ = 'cr13_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.92u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='480n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')

class subckt_fully_differential_pmos(SubCircuitFactory):
    __name__ = 'fully_differential_pmos'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net12', 'net16', 'pmos', l='250n', w='720n')
        self.M('M6', 'voutn', 'vinp', 'net12', 'net16', 'pmos', l='500n', w='480n')
        self.M('M5', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='2.88u')
        self.M('M9', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M8', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='2.88u')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='360n')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='7.68u')

circuit.subcircuit(subckt_cr13_2())
circuit.subcircuit(subckt_fully_differential_pmos())
circuit.subcircuit(subckt_lg_nmos_l1())

circuit.X('IOTA', 'fully_differential_pmos', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR13_2', 'cr13_2', 'biasn', 'vbiasp')

