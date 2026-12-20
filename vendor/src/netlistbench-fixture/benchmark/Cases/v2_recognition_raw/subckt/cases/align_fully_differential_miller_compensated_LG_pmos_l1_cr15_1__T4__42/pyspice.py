from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_miller_compensated_LG_pmos_l1_cr15_1')

class subckt_cr15_1(SubCircuitFactory):
    __name__ = 'cr15_1'
    __nodes__ = ('vbiasp',)
    def __init__(self):
        super().__init__()
        self.R('R1', 'vbiasp', 'gnd!', '47k')
        self.M('M2', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='5.76u')

class subckt_fully_differential_miller_compensated(SubCircuitFactory):
    __name__ = 'fully_differential_miller_compensated'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'net15', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')
        self.M('M1', 'net22', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='720n')
        self.M('M2', 'net15', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='1.92u')
        self.M('M5', 'voutn', 'net22', 'vdd!', 'vdd!', 'pmos', l='250n', w='2.88u')
        self.M('M8', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M3', 'net22', 'vinp', 'net21', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M0', 'net15', 'vinn', 'net21', 'gnd!', 'nmos', l='720n', w='2.88u')
        self.M('M4', 'net21', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M6', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='2.88u')
        self.C('C1', 'voutp', 'net15', '1p')
        self.C('C0', 'voutn', 'net22', '1p')

class subckt_lg_pmos_l1(SubCircuitFactory):
    __name__ = 'lg_pmos_l1'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.92u')

circuit.subcircuit(subckt_cr15_1())
circuit.subcircuit(subckt_fully_differential_miller_compensated())
circuit.subcircuit(subckt_lg_pmos_l1())

circuit.X('IOTA', 'fully_differential_miller_compensated', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_PMOS_L1', 'lg_pmos_l1', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR15_1', 'cr15_1', 'biasp')

