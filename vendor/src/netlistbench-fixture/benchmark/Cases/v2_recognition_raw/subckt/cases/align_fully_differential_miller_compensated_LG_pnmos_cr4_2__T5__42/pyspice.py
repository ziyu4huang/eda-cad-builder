from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_miller_compensated_LG_pnmos_cr4_2')

class subckt_cr4_2(SubCircuitFactory):
    __name__ = 'cr4_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M11', 'net023', 'net024', 'vbiasn', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M8', 'net025', 'net010', 'net023', 'gnd!', 'nmos', l='1u', w='2.88u')
        self.M('M9', 'net024', 'net024', 'net023', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M7', 'net010', 'net010', 'net025', 'gnd!', 'nmos', l='250n', w='2.88u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M0', 'vbiasp', 'net025', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M10', 'net024', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='7.68u')
        self.M('M4', 'net010', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.92u')
        self.M('M3', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='3.84u')
        self.M('M1', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='7.68u')

class subckt_fully_differential_miller_compensated(SubCircuitFactory):
    __name__ = 'fully_differential_miller_compensated'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'net15', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')
        self.M('M1', 'net22', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='360n')
        self.M('M2', 'net15', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.92u')
        self.M('M5', 'voutn', 'net22', 'vdd!', 'vdd!', 'pmos', l='360n', w='360n')
        self.M('M8', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M3', 'net22', 'vinp', 'net21', 'gnd!', 'nmos', l='500n', w='720n')
        self.M('M0', 'net15', 'vinn', 'net21', 'gnd!', 'nmos', l='180n', w='360n')
        self.M('M4', 'net21', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='2.88u')
        self.M('M6', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='480n')
        self.C('C1', 'voutp', 'net15', '1p')
        self.C('C0', 'voutn', 'net22', '1p')

class subckt_lg_pnmos(SubCircuitFactory):
    __name__ = 'lg_pnmos'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='180n', w='360n')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.92u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')

circuit.subcircuit(subckt_cr4_2())
circuit.subcircuit(subckt_fully_differential_miller_compensated())
circuit.subcircuit(subckt_lg_pnmos())

circuit.X('IOTA', 'fully_differential_miller_compensated', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_PNMOS', 'lg_pnmos', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR4_2', 'cr4_2', 'biasn', 'biasp')

