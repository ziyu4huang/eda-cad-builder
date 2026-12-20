from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_gain_boosting_LG_pnmos_4_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.92u')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')
        self.R('R0', 'vbiasn', 'net010', '68k')

class subckt_fully_differential(SubCircuitFactory):
    __name__ = 'fully_differential'
    __nodes__ = ('vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'voutn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='7.68u')
        self.M('M2', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')
        self.M('M4', 'net14', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='2.88u')
        self.M('M3', 'voutn', 'vinp', 'net14', 'gnd!', 'nmos', l='720n', w='720n')
        self.M('M0', 'voutp', 'vinn', 'net14', 'gnd!', 'nmos', l='500n', w='5.76u')

class subckt_fully_differential_gain_boosting(SubCircuitFactory):
    __name__ = 'fully_differential_gain_boosting'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M8', 'voutn', 'net22', 'net23', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M7', 'voutp', 'net19', 'net21', 'gnd!', 'nmos', l='360n', w='2.88u')
        self.M('M3', 'net23', 'vinp', 'net15', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M0', 'net21', 'vinn', 'net15', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M4', 'net15', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.44u')
        self.M('M6', 'voutn', 'net24', 'net25', 'vdd', 'pmos', l='130n', w='5.76u')
        self.M('M5', 'voutp', 'net20', 'net12', 'vdd', 'pmos', l='1u', w='5.76u')
        self.M('M1', 'net25', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='360n')
        self.M('M2', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='480n')
        self.X('I3', 'fully_differential', 'net12', 'net25', 'net24', 'net20', '/')
        self.X('I1', 'fully_differential', 'net23', 'net21', 'net19', 'net22', '/')

class subckt_lg_pnmos_4(SubCircuitFactory):
    __name__ = 'lg_pnmos_4'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.92u')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.44u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='3.84u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='2.88u')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_fully_differential())
circuit.subcircuit(subckt_fully_differential_gain_boosting())
circuit.subcircuit(subckt_lg_pnmos_4())

circuit.X('IOTA', 'fully_differential_gain_boosting', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_PNMOS_4', 'lg_pnmos_4', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'biasp')

