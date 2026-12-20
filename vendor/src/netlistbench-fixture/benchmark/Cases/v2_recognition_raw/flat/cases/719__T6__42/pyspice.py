from PySpice.Spice.Netlist import Circuit

circuit = Circuit('719')

circuit.C('0', 'ib3', 'net16', '100f')
circuit.C('1', 'net16', 'ib2', '10p')
circuit.R('0', 'ib3', 'net16', '1.5k')
circuit.R('1', 'net16', 'ib2', '2.2k')
circuit.M('0', 'vdd', 'vin1', 'ib2', 'vss', 'nmos', l='1u', w='7.68u')
circuit.M('1', 'vdd', 'vin2', 'ib3', 'vss', 'nmos', l='1u', w='1.92u')
circuit.M('2', 'vout1', 'vout1', 'vss', 'vss', 'nmos', l='500n', w='480n')
circuit.M('3', 'net13', 'net13', 'vss', 'vss', 'nmos', l='180n', w='1.92u')
circuit.M('4', 'vout1', 'vref1', 'ib1', 'vdd', 'pmos', l='130n', w='360n')
circuit.M('5', 'net13', 'net16', 'ib1', 'vdd', 'pmos', l='720n', w='5.76u')

