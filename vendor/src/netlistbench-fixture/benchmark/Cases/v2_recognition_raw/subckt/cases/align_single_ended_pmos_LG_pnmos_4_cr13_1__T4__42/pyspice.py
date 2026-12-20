from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_pmos_LG_pnmos_4_cr13_1')

class subckt_cr13_2(SubCircuitFactory):
    __name__ = 'cr13_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='720n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='3.84u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.92u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')

class subckt_lg_pnmos_4(SubCircuitFactory):
    __name__ = 'lg_pnmos_4'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.44u')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='500n', w='480n')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='1.92u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='960n')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='3.84u')

class subckt_single_ended_pmos(SubCircuitFactory):
    __name__ = 'single_ended_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M9', 'voutp', 'net12', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M8', 'net12', 'net12', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.44u')
        self.M('M7', 'voutp', 'vinn', 'net10', 'net14', 'pmos', l='720n', w='5.76u')
        self.M('M6', 'net12', 'vinp', 'net10', 'net14', 'pmos', l='500n', w='1.92u')
        self.M('M5', 'net10', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='720n')

circuit.subcircuit(subckt_cr13_2())
circuit.subcircuit(subckt_lg_pnmos_4())
circuit.subcircuit(subckt_single_ended_pmos())

circuit.X('IOTA', 'single_ended_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PNMOS_4', 'lg_pnmos_4', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR13_2', 'cr13_2', 'biasn', 'biasp')

