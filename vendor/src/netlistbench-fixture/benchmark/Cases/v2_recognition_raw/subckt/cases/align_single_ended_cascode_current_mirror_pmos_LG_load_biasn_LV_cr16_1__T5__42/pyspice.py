from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr16_1')

class subckt_cr16_1(SubCircuitFactory):
    __name__ = 'cr16_1'
    __nodes__ = ('vbiasp',)
    def __init__(self):
        super().__init__()
        self.R('R0', 'vdd!', 'net6', '3.3k')
        self.R('R1', 'vbiasp', 'gnd!', '5.6k')
        self.M('M2', 'vbiasp', 'vbiasp', 'net6', 'vdd!', 'pmos', l='360n', w='5.76u')

class subckt_lg_load_biasn_lv(SubCircuitFactory):
    __name__ = 'lg_load_biasn_lv'
    __nodes__ = ('vbiasn2', 'biasp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'net9', 'vbiasn2', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M15', 'vbiasn2', 'vbiasn2', 'net9', 'gnd!', 'nmos', l='130n', w='2.88u')
        self.M('M14', 'vbiasn2', 'biasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')

class subckt_single_ended_cascode_current_mirror_pmos(SubCircuitFactory):
    __name__ = 'single_ended_cascode_current_mirror_pmos'
    __nodes__ = ('vbiasn2', 'vbiasp', 'vbiasp2', 'vinn')
    def __init__(self):
        super().__init__()
        self.M('M14', 'net025', 'net012', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M13', 'net024', 'net012', 'vdd!', 'vdd!', 'pmos', l='130n', w='720n')
        self.M('M3', 'voutp', 'vbiasp2', 'net025', 'vdd!', 'pmos', l='1u', w='7.68u')
        self.M('M2', 'net012', 'vbiasp2', 'net024', 'vdd!', 'pmos', l='130n', w='480n')
        self.M('M7', 'net11', 'vinn', 'net14', 'net27', 'pmos', l='180n', w='3.84u')
        self.M('M6', 'net16', 'vinp', 'net14', 'net27', 'pmos', l='360n', w='5.76u')
        self.M('M5', 'net14', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M12', 'net29', 'net11', 'gnd!', 'gnd!', 'nmos', l='360n', w='960n')
        self.M('M11', 'net32', 'net16', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M10', 'net33', 'net11', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.44u')
        self.M('M4', 'net26', 'net16', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.44u')
        self.M('M1', 'voutp', 'vbiasn2', 'net29', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M0', 'net012', 'vbiasn2', 'net32', 'gnd!', 'nmos', l='250n', w='3.84u')
        self.M('M9', 'net11', 'vbiasn2', 'net33', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M8', 'net16', 'vbiasn2', 'net26', 'gnd!', 'nmos', l='130n', w='2.88u')

circuit.subcircuit(subckt_cr16_1())
circuit.subcircuit(subckt_lg_load_biasn_lv())
circuit.subcircuit(subckt_single_ended_cascode_current_mirror_pmos())

circuit.X('IOTA', 'single_ended_cascode_current_mirror_pmos', 'lg_vbiasn2', 'lg_vbiasp', 'lg_vbiasp2', 'vinn')
circuit.X('ILG_LOAD_BIASN_LV', 'lg_load_biasn_lv', 'biasp', 'lg_vbiasn2')
circuit.X('IBCR16_1', 'cr16_1', 'biasp')

