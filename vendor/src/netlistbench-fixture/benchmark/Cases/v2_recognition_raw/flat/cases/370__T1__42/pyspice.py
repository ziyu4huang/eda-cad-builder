from PySpice.Spice.Netlist import Circuit

circuit = Circuit('370')

circuit.M('4', 'net05', 'net05', 'vss', 'vss', 'nmos', l='1u', w='1.44u')
circuit.M('1', 'net017', 'net05', 'vss', 'vss', 'nmos', l='130n', w='360n')
circuit.R('0', 'vdd', 'net010', '1k')
circuit.M('13', 'net05', 'net017', 'net010', 'net010', 'pmos', l='250n', w='480n')
circuit.M('3', 'net017', 'net017', 'vdd', 'vdd', 'pmos', l='500n', w='960n')

