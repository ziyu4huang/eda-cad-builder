from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_pmos_LG_pnmos_cr4_2')

class subckt_cr4_2(SubCircuitFactory):
    __name__ = 'cr4_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M11', 'net023', 'net024', 'vbiasn', 'gnd!', 'nmos', l='1u', w='480n')
        self.M('M8', 'net025', 'net010', 'net023', 'gnd!', 'nmos', l='500n', w='7.68u')
        self.M('M9', 'net024', 'net024', 'net023', 'gnd!', 'nmos', l='180n', w='2.88u')
        self.M('M7', 'net010', 'net010', 'net025', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M0', 'vbiasp', 'net025', 'gnd!', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M10', 'net024', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='720n')
        self.M('M4', 'net010', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='2.88u')
        self.M('M3', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='960n')
        self.M('M1', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='720n')

class subckt_fully_differential_pmos(SubCircuitFactory):
    __name__ = 'fully_differential_pmos'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net12', 'net16', 'pmos', l='130n', w='960n')
        self.M('M6', 'voutn', 'vinp', 'net12', 'net16', 'pmos', l='180n', w='3.84u')
        self.M('M5', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M9', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M8', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='7.68u')

class subckt_lg_pnmos(SubCircuitFactory):
    __name__ = 'lg_pnmos'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='180n', w='720n')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='720n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='480n')

circuit.subcircuit(subckt_cr4_2())
circuit.subcircuit(subckt_fully_differential_pmos())
circuit.subcircuit(subckt_lg_pnmos())

circuit.X('IOTA', 'fully_differential_pmos', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_PNMOS', 'lg_pnmos', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR4_2', 'cr4_2', 'biasn', 'biasp')

