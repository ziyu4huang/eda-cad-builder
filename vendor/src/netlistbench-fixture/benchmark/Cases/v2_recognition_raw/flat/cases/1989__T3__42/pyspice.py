from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1989')

circuit.M('0', 'vout1', 'vin2', 'net11', 'net18', 'pmos', l='250n', w='720n')
circuit.M('1', 'net13', 'vin1', 'net11', 'net18', 'pmos', l='1u', w='1.92u')
circuit.M('2', 'net11', 'net1004', 'vdd', 'vdd', 'pmos', l='1u', w='1.44u')
circuit.M('3', 'vout1', 'net17', 'net20', 'vss', 'nmos', l='360n', w='3.84u')
circuit.M('4', 'net13', 'net17', 'net19', 'vss', 'nmos', l='180n', w='7.68u')
circuit.M('5', 'net20', 'net13', 'vss', 'vss', 'nmos', l='360n', w='960n')
circuit.M('6', 'net19', 'net13', 'vss', 'vss', 'nmos', l='360n', w='1.44u')
circuit.M('7', 'vb1', 'vb1', 'vss', 'vss', 'nmos', l='500n', w='480n')
circuit.M('8', 'net1004', 'net1007', 'vss', 'vss', 'nmos', l='180n', w='720n')
circuit.M('9', 'vb1', 'net1004', 'vdd', 'vdd', 'pmos', l='130n', w='2.88u')
circuit.M('10', 'net1004', 'net1004', 'vdd', 'vdd', 'pmos', l='180n', w='1.44u')
circuit.M('11', 'vb2', 'vb2', 'vdd', 'vdd', 'pmos', l='250n', w='7.68u')
circuit.M('12', 'net1007', 'vb2', 'vdd', 'vdd', 'pmos', l='360n', w='360n')
circuit.R('0', 'net15', 'vss', '18k')
circuit.M('13', 'net1007', 'net1007', 'vss', 'vss', 'nmos', l='360n', w='960n')
circuit.M('14', 'vb2', 'net1007', 'net15', 'vss', 'nmos', l='720n', w='1.44u')

