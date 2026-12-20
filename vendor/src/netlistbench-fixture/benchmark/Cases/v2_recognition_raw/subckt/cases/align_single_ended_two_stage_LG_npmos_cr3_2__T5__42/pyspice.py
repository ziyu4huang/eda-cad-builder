from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_two_stage_LG_npmos_cr3_2')

class subckt_cr3_2(SubCircuitFactory):
    __name__ = 'cr3_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.92u')
        self.R('R0', 'net15', 'gnd!', '100')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='250n', w='1.44u')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='5.76u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='1u', w='5.76u')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='130n', w='960n')

class subckt_single_ended_two_stage(SubCircuitFactory):
    __name__ = 'single_ended_two_stage'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'net16', 'net20', 'vdd!', 'vdd!', 'pmos', l='130n', w='960n')
        self.M('M2', 'net12', 'net20', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')
        self.M('M9', 'net9', 'net12', 'vdd!', 'vdd!', 'pmos', l='500n', w='5.76u')
        self.M('M5', 'voutp', 'net16', 'vdd!', 'vdd!', 'pmos', l='250n', w='1.92u')
        self.M('M7', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='2.88u')
        self.M('M3', 'net16', 'vinp', 'net15', 'gnd!', 'nmos', l='180n', w='1.92u')
        self.M('M0', 'net12', 'vinn', 'net15', 'gnd!', 'nmos', l='500n', w='480n')
        self.M('M4', 'net15', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M6', 'voutp', 'net9', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.92u')

circuit.subcircuit(subckt_cr3_2())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended_two_stage())

circuit.X('IOTA', 'single_ended_two_stage', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR3_2', 'cr3_2', 'biasn', 'vbiasp')

