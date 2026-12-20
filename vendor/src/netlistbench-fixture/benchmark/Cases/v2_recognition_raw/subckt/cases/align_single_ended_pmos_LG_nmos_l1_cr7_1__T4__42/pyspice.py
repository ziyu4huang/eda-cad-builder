from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_pmos_LG_nmos_l1_cr7_1')

class subckt_cr7_1(SubCircuitFactory):
    __name__ = 'cr7_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('R1', 'vbiasn', 'net7', '1k')
        self.R('R0', 'vdd!', 'net7', '68k')
        self.R('RF', 'vdd!', 'vbiasn', '220')
        self.M('M1', 'net7', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='360n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='1.44u')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='1.92u')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.92u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.92u')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='720n')

class subckt_single_ended_pmos(SubCircuitFactory):
    __name__ = 'single_ended_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M9', 'voutp', 'net12', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')
        self.M('M8', 'net12', 'net12', 'gnd!', 'gnd!', 'nmos', l='130n', w='2.88u')
        self.M('M7', 'voutp', 'vinn', 'net10', 'net14', 'pmos', l='1u', w='5.76u')
        self.M('M6', 'net12', 'vinp', 'net10', 'net14', 'pmos', l='1u', w='5.76u')
        self.M('M5', 'net10', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='3.84u')

circuit.subcircuit(subckt_cr7_1())
circuit.subcircuit(subckt_lg_nmos_l1())
circuit.subcircuit(subckt_single_ended_pmos())

circuit.X('IOTA', 'single_ended_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR7_1', 'cr7_1', 'biasn')

