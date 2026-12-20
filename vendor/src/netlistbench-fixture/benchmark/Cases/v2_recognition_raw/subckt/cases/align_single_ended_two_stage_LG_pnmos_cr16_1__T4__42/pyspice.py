from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_two_stage_LG_pnmos_cr16_1')

class subckt_cr16_1(SubCircuitFactory):
    __name__ = 'cr16_1'
    __nodes__ = ('vbiasp',)
    def __init__(self):
        super().__init__()
        self.R('R0', 'vdd!', 'net6', '390')
        self.R('R1', 'vbiasp', 'gnd!', '2.7k')
        self.M('M2', 'vbiasp', 'vbiasp', 'net6', 'vdd!', 'pmos', l='360n', w='480n')

class subckt_lg_pnmos(SubCircuitFactory):
    __name__ = 'lg_pnmos'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='960n')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.92u')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='7.68u')

class subckt_single_ended_two_stage(SubCircuitFactory):
    __name__ = 'single_ended_two_stage'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'net16', 'net20', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M2', 'net12', 'net20', 'vdd!', 'vdd!', 'pmos', l='250n', w='720n')
        self.M('M9', 'net9', 'net12', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.92u')
        self.M('M5', 'voutp', 'net16', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M7', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')
        self.M('M3', 'net16', 'vinp', 'net15', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M0', 'net12', 'vinn', 'net15', 'gnd!', 'nmos', l='130n', w='7.68u')
        self.M('M4', 'net15', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M6', 'voutp', 'net9', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.44u')

circuit.subcircuit(subckt_cr16_1())
circuit.subcircuit(subckt_lg_pnmos())
circuit.subcircuit(subckt_single_ended_two_stage())

circuit.X('IOTA', 'single_ended_two_stage', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PNMOS', 'lg_pnmos', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR16_1', 'cr16_1', 'biasp')

