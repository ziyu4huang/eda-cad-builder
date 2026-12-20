from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_pmos_LG_nmos_cr3_2')

class subckt_cr3_2(SubCircuitFactory):
    __name__ = 'cr3_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.44u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='3.84u')
        self.R('R0', 'net15', 'gnd!', '10k')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='130n', w='2.88u')

class subckt_fully_differential_pmos(SubCircuitFactory):
    __name__ = 'fully_differential_pmos'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net12', 'net16', 'pmos', l='720n', w='2.88u')
        self.M('M6', 'voutn', 'vinp', 'net12', 'net16', 'pmos', l='130n', w='480n')
        self.M('M5', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='2.88u')
        self.M('M9', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='720n')
        self.M('M8', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='480n')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='360n')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='480n')

circuit.subcircuit(subckt_cr3_2())
circuit.subcircuit(subckt_fully_differential_pmos())
circuit.subcircuit(subckt_lg_nmos())

circuit.X('IOTA', 'fully_differential_pmos', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR3_2', 'cr3_2', 'biasn', 'biasp')

