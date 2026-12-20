from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_two_stage_LG_nmos_l1_cr3_2')

class subckt_cr3_2(SubCircuitFactory):
    __name__ = 'cr3_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='7.68u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.44u')
        self.R('R0', 'net15', 'gnd!', '330')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='180n', w='480n')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='720n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='960n')

class subckt_single_ended_two_stage(SubCircuitFactory):
    __name__ = 'single_ended_two_stage'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'net16', 'net20', 'vdd!', 'vdd!', 'pmos', l='720n', w='7.68u')
        self.M('M2', 'net12', 'net20', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')
        self.M('M9', 'net9', 'net12', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')
        self.M('M5', 'voutp', 'net16', 'vdd!', 'vdd!', 'pmos', l='1u', w='7.68u')
        self.M('M7', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M3', 'net16', 'vinp', 'net15', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M0', 'net12', 'vinn', 'net15', 'gnd!', 'nmos', l='130n', w='2.88u')
        self.M('M4', 'net15', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M6', 'voutp', 'net9', 'gnd!', 'gnd!', 'nmos', l='720n', w='7.68u')

circuit.subcircuit(subckt_cr3_2())
circuit.subcircuit(subckt_lg_nmos_l1())
circuit.subcircuit(subckt_single_ended_two_stage())

circuit.X('IOTA', 'single_ended_two_stage', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR3_2', 'cr3_2', 'biasn', 'vbiasp')

