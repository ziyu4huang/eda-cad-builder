from PySpice.Spice.Netlist import Circuit

circuit = Circuit('247')

circuit.R('2', 'vss', 'net7', '2.7k')
circuit.R('1', 'iin1', 'net7', '820')
circuit.R('0', 'vdd', 'net6', '270')
circuit.M('1', 'iout1', 'net6', 'net7', 'vss', 'nmos', l='130n', w='3.84u')
circuit.M('0', 'net6', 'iin1', 'vss', 'vss', 'nmos', l='360n', w='360n')

