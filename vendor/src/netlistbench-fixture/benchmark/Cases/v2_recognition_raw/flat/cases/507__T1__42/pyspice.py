from PySpice.Spice.Netlist import Circuit

circuit = Circuit('507')

circuit.M('0', 'net5', 'vrf1', 'vss', 'vss', 'nmos', l='360n', w='960n')
circuit.M('3', 'vif1', 'vlo1', 'net5', 'vss', 'nmos', l='720n', w='720n')
circuit.M('2', 'vif2', 'vlo2', 'net5', 'vss', 'nmos', l='360n', w='5.76u')
circuit.R('0', 'vdd', 'vif1', '820')
circuit.R('1', 'vdd', 'vif2', '3.3k')
circuit.M('1', 'net5', 'vb1', 'vdd', 'vdd', 'pmos', l='130n', w='2.88u')

