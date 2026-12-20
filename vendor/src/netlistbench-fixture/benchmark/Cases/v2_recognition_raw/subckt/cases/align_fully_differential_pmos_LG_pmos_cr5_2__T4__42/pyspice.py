from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_pmos_LG_pmos_cr5_2')

class subckt_cr5_2(SubCircuitFactory):
    __name__ = 'cr5_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M5', 'net014', 'net014', 'gnd!', 'gnd!', 'nmos', l='1u', w='3.84u')
        self.M('M4', 'net15', 'net014', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='250n', w='7.68u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='5.76u')
        self.M('M6', 'net014', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')

class subckt_fully_differential_pmos(SubCircuitFactory):
    __name__ = 'fully_differential_pmos'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net12', 'net16', 'pmos', l='720n', w='2.88u')
        self.M('M6', 'voutn', 'vinp', 'net12', 'net16', 'pmos', l='1u', w='360n')
        self.M('M5', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')
        self.M('M9', 'voutp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M8', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')

class subckt_lg_pmos(SubCircuitFactory):
    __name__ = 'lg_pmos'
    __nodes__ = ('biasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='720n')

circuit.subcircuit(subckt_cr5_2())
circuit.subcircuit(subckt_fully_differential_pmos())
circuit.subcircuit(subckt_lg_pmos())

circuit.X('IOTA', 'fully_differential_pmos', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_PMOS', 'lg_pmos', 'biasn', 'lg_vbiasp')
circuit.X('IBCR5_2', 'cr5_2', 'biasn', 'vbiasp')

