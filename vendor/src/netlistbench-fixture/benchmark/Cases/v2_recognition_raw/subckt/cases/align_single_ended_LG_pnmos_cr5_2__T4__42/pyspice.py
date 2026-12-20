from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_LG_pnmos_cr5_2')

class subckt_cr5_2(SubCircuitFactory):
    __name__ = 'cr5_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M5', 'net014', 'net014', 'gnd!', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M4', 'net15', 'net014', 'gnd!', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='480n')
        self.M('M6', 'net014', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='7.68u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='5.76u')

class subckt_lg_pnmos(SubCircuitFactory):
    __name__ = 'lg_pnmos'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.44u')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='720n', w='5.76u')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='250n', w='5.76u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='720n')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='3.84u')

class subckt_single_ended(SubCircuitFactory):
    __name__ = 'single_ended'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net16', 'gnd!', 'nmos', l='130n', w='480n')
        self.M('M0', 'vbiasp', 'vinn', 'net16', 'gnd!', 'nmos', l='360n', w='2.88u')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M1', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='360n')
        self.M('M2', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='3.84u')

circuit.subcircuit(subckt_cr5_2())
circuit.subcircuit(subckt_lg_pnmos())
circuit.subcircuit(subckt_single_ended())

circuit.X('IOTA', 'single_ended', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PNMOS', 'lg_pnmos', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR5_2', 'cr5_2', 'biasn', 'biasp')

