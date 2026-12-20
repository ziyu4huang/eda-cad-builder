from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_pmos_LG_nmos_cr16_1')

class subckt_cr16_1(SubCircuitFactory):
    __name__ = 'cr16_1'
    __nodes__ = ('vbiasp',)
    def __init__(self):
        super().__init__()
        self.R('R0', 'vdd!', 'net6', '120')
        self.R('R1', 'vbiasp', 'gnd!', '820')
        self.M('M2', 'vbiasp', 'vbiasp', 'net6', 'vdd!', 'pmos', l='500n', w='3.84u')

class subckt_fully_differential_pmos(SubCircuitFactory):
    __name__ = 'fully_differential_pmos'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net12', 'net16', 'pmos', l='250n', w='360n')
        self.M('M6', 'voutn', 'vinp', 'net12', 'net16', 'pmos', l='130n', w='1.44u')
        self.M('M5', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='360n')
        self.M('M9', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M8', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.92u')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='2.88u')

circuit.subcircuit(subckt_cr16_1())
circuit.subcircuit(subckt_fully_differential_pmos())
circuit.subcircuit(subckt_lg_nmos())

circuit.X('IOTA', 'fully_differential_pmos', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR16_1', 'cr16_1', 'biasp')

