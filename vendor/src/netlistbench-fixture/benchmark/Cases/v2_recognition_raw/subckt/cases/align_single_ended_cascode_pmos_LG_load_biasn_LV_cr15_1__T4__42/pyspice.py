from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_cascode_pmos_LG_load_biasn_LV_cr15_1')

class subckt_cr15_1(SubCircuitFactory):
    __name__ = 'cr15_1'
    __nodes__ = ('vbiasp',)
    def __init__(self):
        super().__init__()
        self.R('R1', 'vbiasp', 'gnd!', '15k')
        self.M('M2', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='960n')

class subckt_lg_load_biasn_lv(SubCircuitFactory):
    __name__ = 'lg_load_biasn_lv'
    __nodes__ = ('vbiasn2', 'biasp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'net9', 'vbiasn2', 'gnd!', 'gnd!', 'nmos', l='250n', w='360n')
        self.M('M15', 'vbiasn2', 'vbiasn2', 'net9', 'gnd!', 'nmos', l='130n', w='480n')
        self.M('M14', 'vbiasn2', 'biasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='7.68u')

class subckt_single_ended_cascode_pmos(SubCircuitFactory):
    __name__ = 'single_ended_cascode_pmos'
    __nodes__ = ('vbiasn1', 'vbiasn2', 'vbiasp1', 'vbiasp2', 'vinn', 'vinp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'net28', 'vinn', 'net12', 'net22', 'pmos', l='500n', w='3.84u')
        self.M('M3', 'net29', 'vinp', 'net12', 'net22', 'pmos', l='180n', w='1.92u')
        self.M('M0', 'net12', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='130n', w='1.44u')
        self.M('M6', 'net16', 'vbiasp2', 'net25', 'vdd!', 'pmos', l='720n', w='3.84u')
        self.M('M5', 'voutp', 'vbiasp2', 'net24', 'vdd!', 'pmos', l='360n', w='1.44u')
        self.M('M2', 'net25', 'net16', 'vdd!', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M1', 'net24', 'net16', 'vdd!', 'vdd!', 'pmos', l='130n', w='720n')
        self.M('M10', 'net29', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='500n', w='7.68u')
        self.M('M9', 'net28', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='360n', w='480n')
        self.M('M8', 'net16', 'vbiasn2', 'net29', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M7', 'voutp', 'vbiasn2', 'net28', 'gnd!', 'nmos', l='360n', w='360n')

circuit.subcircuit(subckt_cr15_1())
circuit.subcircuit(subckt_lg_load_biasn_lv())
circuit.subcircuit(subckt_single_ended_cascode_pmos())

circuit.X('IOTA', 'single_ended_cascode_pmos', 'lg_vbiasn1', 'lg_vbiasn2', 'lg_vbiasp1', 'lg_vbiasp2', 'vinn', 'vinp')
circuit.X('ILG_LOAD_BIASN_LV', 'lg_load_biasn_lv', 'biasp', 'lg_vbiasn2')
circuit.X('IBCR15_1', 'cr15_1', 'biasp')

