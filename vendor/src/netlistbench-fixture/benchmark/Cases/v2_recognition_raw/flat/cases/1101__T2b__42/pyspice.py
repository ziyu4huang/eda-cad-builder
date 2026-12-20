from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1101')

circuit.M('1', 'iout2', 'vin1', 'net15', 'vss', 'nmos', l='250n', w='960n')
circuit.M('0', 'iout1', 'vin2', 'net13', 'vss', 'nmos', l='250n', w='2.88u')
circuit.C('1', 'iout1', 'vin1', '100f')
circuit.C('0', 'iout2', 'vin2', '50f')
circuit.L('1', 'vss', 'net15', '4.7n')
circuit.L('0', 'net13', 'vss', '47n')

