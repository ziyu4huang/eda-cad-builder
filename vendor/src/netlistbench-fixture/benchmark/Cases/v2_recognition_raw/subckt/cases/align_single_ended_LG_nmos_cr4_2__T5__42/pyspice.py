from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_LG_nmos_cr4_2')

class subckt_cr4_2(SubCircuitFactory):
    __name__ = 'cr4_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M11', 'net023', 'net024', 'vbiasn', 'gnd!', 'nmos', l='250n', w='480n')
        self.M('M8', 'net025', 'net010', 'net023', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M9', 'net024', 'net024', 'net023', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M7', 'net010', 'net010', 'net025', 'gnd!', 'nmos', l='500n', w='360n')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M0', 'vbiasp', 'net025', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M10', 'net024', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='3.84u')
        self.M('M4', 'net010', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')
        self.M('M3', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.92u')
        self.M('M1', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.92u')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='480n')

class subckt_single_ended(SubCircuitFactory):
    __name__ = 'single_ended'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net16', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M0', 'vbiasp', 'vinn', 'net16', 'gnd!', 'nmos', l='180n', w='720n')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M1', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='720n')
        self.M('M2', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='720n')

circuit.subcircuit(subckt_cr4_2())
circuit.subcircuit(subckt_lg_nmos())
circuit.subcircuit(subckt_single_ended())

circuit.X('IOTA', 'single_ended', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR4_2', 'cr4_2', 'biasn', 'biasp')

