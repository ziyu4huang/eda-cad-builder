from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_LG_nmos_cr6_3')

class subckt_cr6_3(SubCircuitFactory):
    __name__ = 'cr6_3'
    __nodes__ = ('vbiasn1', 'vbiasn2', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn2', 'vbiasn1', 'gnd!', 'nmos', l='250n', w='2.88u')
        self.M('M0', 'vbiasn2', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='720n', w='7.68u')
        self.M('M4', 'vbiasn1', 'net15', 'gnd!', 'gnd!', 'nmos', l='360n', w='480n')
        self.M('M5', 'net15', 'net15', 'gnd!', 'gnd!', 'nmos', l='720n', w='3.84u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='1.92u')
        self.M('M1', 'vbiasn2', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='5.76u')
        self.M('M6', 'net15', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.44u')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='480n')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='720n')

class subckt_single_ended(SubCircuitFactory):
    __name__ = 'single_ended'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net16', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M0', 'vbiasp', 'vinn', 'net16', 'gnd!', 'nmos', l='1u', w='480n')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M1', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M2', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='3.84u')

circuit.subcircuit(subckt_cr6_3())
circuit.subcircuit(subckt_lg_nmos())
circuit.subcircuit(subckt_single_ended())

circuit.X('IOTA', 'single_ended', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR6_3', 'cr6_3', 'biasn1', 'biasn2', 'biasp')

