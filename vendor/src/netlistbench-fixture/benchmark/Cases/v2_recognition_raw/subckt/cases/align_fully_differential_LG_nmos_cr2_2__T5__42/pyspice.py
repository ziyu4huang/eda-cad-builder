from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_LG_nmos_cr2_2')

class subckt_cr2_2_wilson(SubCircuitFactory):
    __name__ = 'cr2_2_wilson'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.R('R0', 'vbiasn', 'gnd!', '68k')
        self.M('M2', 'vbiasp', 'net12', 'vbiasn', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M0', 'net12', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')
        self.M('M1', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='360n')

class subckt_fully_differential(SubCircuitFactory):
    __name__ = 'fully_differential'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'voutn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.44u')
        self.M('M2', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='1.92u')
        self.M('M4', 'net14', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='960n')
        self.M('M3', 'voutn', 'vinp', 'net14', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M0', 'voutp', 'vinn', 'net14', 'gnd!', 'nmos', l='130n', w='720n')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='360n')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')

circuit.subcircuit(subckt_cr2_2_wilson())
circuit.subcircuit(subckt_fully_differential())
circuit.subcircuit(subckt_lg_nmos())

circuit.X('IOTA', 'fully_differential', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR2_2_WILSON', 'cr2_2_wilson', 'biasn', 'biasp')

