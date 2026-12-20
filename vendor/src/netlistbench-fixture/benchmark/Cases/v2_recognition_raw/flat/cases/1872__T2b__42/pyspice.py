from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1872')

circuit.M('0', 'vout1', 'net17', 'vdd', 'vdd', 'pmos', l='180n', w='360n')
circuit.M('1', 'net17', 'net17', 'vdd', 'vdd', 'pmos', l='500n', w='1.92u')
circuit.M('2', 'net9', 'vin2', 'net13', 'net22', 'pmos', l='500n', w='960n')
circuit.M('3', 'net15', 'vin1', 'net13', 'net22', 'pmos', l='360n', w='1.44u')
circuit.M('4', 'net13', 'net1004', 'vdd', 'vdd', 'pmos', l='720n', w='5.76u')
circuit.M('5', 'vout1', 'net9', 'vss', 'vss', 'nmos', l='500n', w='360n')
circuit.M('6', 'net17', 'net15', 'vss', 'vss', 'nmos', l='250n', w='360n')
circuit.M('7', 'net9', 'net9', 'vss', 'vss', 'nmos', l='250n', w='5.76u')
circuit.M('8', 'net15', 'net15', 'vss', 'vss', 'nmos', l='1u', w='1.44u')
circuit.M('9', 'net1004', 'net1007', 'vss', 'vss', 'nmos', l='500n', w='1.92u')
circuit.M('10', 'net1004', 'net1004', 'vdd', 'vdd', 'pmos', l='360n', w='720n')
circuit.R('0', 'net1007', 'vss', '680')
circuit.M('11', 'vb1', 'net12', 'net1007', 'vss', 'nmos', l='180n', w='480n')
circuit.M('12', 'net12', 'net1007', 'vss', 'vss', 'nmos', l='250n', w='1.44u')
circuit.M('13', 'vb1', 'vb1', 'vdd', 'vdd', 'pmos', l='720n', w='1.44u')
circuit.M('14', 'net12', 'vb1', 'vdd', 'vdd', 'pmos', l='500n', w='960n')

