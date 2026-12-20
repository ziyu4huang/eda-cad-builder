from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_gain_boosting_LG_nmos_cr6_3')

class subckt_cr6_3(SubCircuitFactory):
    __name__ = 'cr6_3'
    __nodes__ = ('vbiasn1', 'vbiasn2', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn2', 'vbiasn1', 'gnd!', 'nmos', l='500n', w='480n')
        self.M('M0', 'vbiasn2', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='500n', w='3.84u')
        self.M('M4', 'vbiasn1', 'net15', 'gnd!', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M5', 'net15', 'net15', 'gnd!', 'gnd!', 'nmos', l='720n', w='3.84u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.44u')
        self.M('M1', 'vbiasn2', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='720n')
        self.M('M6', 'net15', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='360n')

class subckt_fully_differential(SubCircuitFactory):
    __name__ = 'fully_differential'
    __nodes__ = ('vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'voutn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M2', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='1.92u')
        self.M('M4', 'net14', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='1.92u')
        self.M('M3', 'voutn', 'vinp', 'net14', 'gnd!', 'nmos', l='500n', w='360n')
        self.M('M0', 'voutp', 'vinn', 'net14', 'gnd!', 'nmos', l='250n', w='960n')

class subckt_fully_differential_gain_boosting(SubCircuitFactory):
    __name__ = 'fully_differential_gain_boosting'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M8', 'voutn', 'net22', 'net23', 'gnd!', 'nmos', l='500n', w='1.92u')
        self.M('M7', 'voutp', 'net19', 'net21', 'gnd!', 'nmos', l='180n', w='960n')
        self.M('M3', 'net23', 'vinp', 'net15', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M0', 'net21', 'vinn', 'net15', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M4', 'net15', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M6', 'voutn', 'net24', 'net25', 'vdd', 'pmos', l='130n', w='720n')
        self.M('M5', 'voutp', 'net20', 'net12', 'vdd', 'pmos', l='180n', w='7.68u')
        self.M('M1', 'net25', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='960n')
        self.M('M2', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='3.84u')
        self.X('I3', 'fully_differential', 'net12', 'net25', 'net24', 'net20', '/')
        self.X('I1', 'fully_differential', 'net23', 'net21', 'net19', 'net22', '/')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.92u')

circuit.subcircuit(subckt_cr6_3())
circuit.subcircuit(subckt_fully_differential())
circuit.subcircuit(subckt_fully_differential_gain_boosting())
circuit.subcircuit(subckt_lg_nmos())

circuit.X('IOTA', 'fully_differential_gain_boosting', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR6_3', 'cr6_3', 'biasn1', 'biasn2', 'biasp')

