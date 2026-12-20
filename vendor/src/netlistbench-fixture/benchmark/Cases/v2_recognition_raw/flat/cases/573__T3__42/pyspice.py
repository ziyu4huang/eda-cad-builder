from PySpice.Spice.Netlist import Circuit

circuit = Circuit('573')

circuit.M('5', 'vout1', 'vout2', 'net38', 'vss', 'nmos', l='360n', w='960n')
circuit.M('4', 'vout2', 'vout1', 'net38', 'vss', 'nmos', l='720n', w='480n')
circuit.M('3', 'vout2', 'vout2', 'net41', 'vss', 'nmos', l='180n', w='720n')
circuit.M('2', 'vout1', 'vout1', 'net41', 'vss', 'nmos', l='1u', w='1.44u')
circuit.M('1', 'net41', 'vin2', 'vss', 'vss', 'nmos', l='360n', w='1.92u')
circuit.M('0', 'net38', 'vin1', 'vss', 'vss', 'nmos', l='130n', w='360n')
circuit.L('1', 'vdd', 'vout2', '33n')
circuit.L('0', 'vdd', 'vout1', '10n')

