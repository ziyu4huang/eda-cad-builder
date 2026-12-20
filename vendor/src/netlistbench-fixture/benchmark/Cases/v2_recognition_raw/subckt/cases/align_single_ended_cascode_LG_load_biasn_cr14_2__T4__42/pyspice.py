from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_cascode_LG_load_biasn_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='7.68u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.R('R0', 'vbiasn', 'net010', '3.9k')

class subckt_lg_load_biasn(SubCircuitFactory):
    __name__ = 'lg_load_biasn'
    __nodes__ = ('vbiasn1', 'vbiasn2', 'biasp')
    def __init__(self):
        super().__init__()
        self.M('M15', 'vbiasn2', 'vbiasn2', 'vbiasn1', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M13', 'vbiasn1', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M14', 'vbiasn2', 'biasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')

class subckt_single_ended_cascode(SubCircuitFactory):
    __name__ = 'single_ended_cascode'
    __nodes__ = ('vbiasn1', 'vbiasn2', 'vbiasp1', 'vbiasp2', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M10', 'net27', 'net12', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.44u')
        self.M('M9', 'net21', 'net12', 'gnd!', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M8', 'net12', 'vbiasn2', 'net27', 'gnd!', 'nmos', l='250n', w='480n')
        self.M('M7', 'voutn', 'vbiasn2', 'net21', 'gnd!', 'nmos', l='250n', w='1.92u')
        self.M('M3', 'net32', 'vinp', 'net10', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M0', 'net26', 'vinn', 'net10', 'gnd!', 'nmos', l='1u', w='3.84u')
        self.M('M4', 'net10', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='130n', w='480n')
        self.M('M6', 'net12', 'vbiasp2', 'net26', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M5', 'voutn', 'vbiasp2', 'net32', 'vdd!', 'pmos', l='1u', w='5.76u')
        self.M('M1', 'net32', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='500n', w='3.84u')
        self.M('M2', 'net26', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='500n', w='3.84u')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_lg_load_biasn())
circuit.subcircuit(subckt_single_ended_cascode())

circuit.X('IOTA', 'single_ended_cascode', 'lg_vbiasn1', 'lg_vbiasn2', 'lg_vbiasp1', 'lg_vbiasp2', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_LOAD_BIASN', 'lg_load_biasn', 'biasp', 'lg_vbiasn1', 'lg_vbiasn2')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'biasp')

