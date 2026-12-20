from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_pmos_LG_npmos_cr4_2')

class subckt_cr4_2(SubCircuitFactory):
    __name__ = 'cr4_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M11', 'net023', 'net024', 'vbiasn', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M8', 'net025', 'net010', 'net023', 'gnd!', 'nmos', l='360n', w='7.68u')
        self.M('M9', 'net024', 'net024', 'net023', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M7', 'net010', 'net010', 'net025', 'gnd!', 'nmos', l='180n', w='720n')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='360n')
        self.M('M0', 'vbiasp', 'net025', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M10', 'net024', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='1.92u')
        self.M('M4', 'net010', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M3', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')
        self.M('M1', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='7.68u')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='3.84u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='960n')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.44u')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')

class subckt_single_ended_pmos(SubCircuitFactory):
    __name__ = 'single_ended_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M9', 'voutp', 'net12', 'gnd!', 'gnd!', 'nmos', l='720n', w='5.76u')
        self.M('M8', 'net12', 'net12', 'gnd!', 'gnd!', 'nmos', l='500n', w='360n')
        self.M('M7', 'voutp', 'vinn', 'net10', 'net14', 'pmos', l='130n', w='960n')
        self.M('M6', 'net12', 'vinp', 'net10', 'net14', 'pmos', l='180n', w='720n')
        self.M('M5', 'net10', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')

circuit.subcircuit(subckt_cr4_2())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended_pmos())

circuit.X('IOTA', 'single_ended_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR4_2', 'cr4_2', 'biasn', 'vbiasp')

