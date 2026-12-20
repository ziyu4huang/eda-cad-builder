"""Portable negative-only SMT stimulus discovery plus independent original SAT confirmation."""
from pathlib import Path
from datetime import datetime,timezone
import hashlib,json,os,re,shutil,signal,subprocess,sys,time
import run_event_transition_sec as original
import run_unconstrained_event_sec as event
import run_state_correspondence_sec as state
import miter_scope_bounded_prefix_v2 as miter_scope
import output_witness_fixed64_grouped_prefix as trace

PROFILE='checked_initialized_output_witness_fixed64_grouped_prefix_v1'


def read(path):return json.loads(Path(path).read_text())
def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()
def write(path,data):path.write_text(json.dumps(data,indent=2)+'\n')
def require(value,message):
    if not value:raise ValueError(message)


def resident_bytes(pid):
    """Count resident pages for this owned worker and its actual descendants."""
    pending = [pid]
    visited = set()
    total = 0
    while pending:
        current = pending.pop()
        if current in visited:
            continue
        visited.add(current)
        process = Path('/proc') / str(current)
        try:
            match = re.search(r'^VmRSS:\s+(\d+)\s+kB$', (process / 'status').read_text(), re.M)
            if match:
                total += int(match.group(1)) * 1024
            children = process / 'task' / str(current) / 'children'
            pending.extend(int(value) for value in children.read_text().split())
        except (FileNotFoundError, ProcessLookupError):
            continue
    return total


def executable(value):
    path=Path(value)
    resolved=path.resolve(strict=True)if path.is_file()else Path(shutil.which(value)or'')
    require(resolved.is_file(),'Required negative-witness tool is unavailable: '+str(value))
    return resolved


def tools_for(yosys):
    yosys=executable(yosys)
    smtbmc=executable(str(yosys.parent/'yosys-smtbmc'))if(yosys.parent/'yosys-smtbmc').is_file()else executable('yosys-smtbmc')
    z3=executable(str(yosys.parent/'z3'))if(yosys.parent/'z3').is_file()else executable('z3')
    paths={str(p):sha(p)for p in(yosys,smtbmc,z3,Path(sys.executable).resolve(strict=True))}
    for prefix in(smtbmc.parent/'share/python3',smtbmc.parent.parent/'share/yosys/python3'):
        for name in('smtio.py','ywio.py'):
            if(prefix/name).is_file():paths[str(prefix/name)]=sha(prefix/name)
    return yosys,smtbmc,z3,paths


def bounded(command,work,label,environment=None,wall_seconds=55):
    work=Path(work);log=work/(label+'.log')
    write(work/(label+'.command.json'),command)
    with log.open('xb')as stream:
        child=subprocess.Popen(command,cwd=work,env=environment,stdout=stream,stderr=subprocess.STDOUT,start_new_session=True)
        write(work/(label+'.launch.json'),{'pid':child.pid,'started_at':datetime.now(timezone.utc).isoformat(),
            'memory_bound_kind':'owned_process_tree_RSS','memory_bound_bytes':4*1024**3,'wall_deadline_seconds':wall_seconds})
        deadline=time.monotonic()+wall_seconds;peak=0
        while child.poll()is None:
            rss=resident_bytes(child.pid);peak=max(peak,rss)
            hold=('Negative witness step wall deadline exhausted'if time.monotonic()>deadline
                  else'Negative witness step exceeded4GiB owned RSS'if rss>4*1024**3 else None)
            if hold:
                os.killpg(child.pid,signal.SIGTERM)
                try:child.wait(timeout=5)
                except subprocess.TimeoutExpired:os.killpg(child.pid,signal.SIGKILL);child.wait()
                write(work/(label+'.execution.json'),{'hold':hold,'peak_owned_tree_RSS_bytes':peak,'automatic_retry':False})
                raise ValueError(hold+'; hold without retry')
            time.sleep(.25)
    write(work/(label+'.execution.json'),{'returncode':child.returncode,'peak_owned_tree_RSS_bytes':peak,'automatic_retry':False})
    return child.returncode


def original_scope(local):
    sources=[read(local/side/'source.json')for side in('golden','revised')]
    require(len(sources[0]['modules'])==len(sources[1]['modules'])==1,'Complete single lowered source top required')
    top=next(iter(sources[0]['modules']));require(set(sources[1]['modules'])=={top},'Whole source tops differ')
    source=[v['modules'][top]for v in sources]
    bits=[event.source_state(m)for m in source];known=[state.initialization(m)for m in source]
    source_pairs=state.mapping(source[0],source[1],bits[0],bits[1],'')
    require(all(known[0].get(bits[0][a])==known[1].get(bits[1][b])for a,b in source_pairs),'Source initialization domains differ')
    exposed=read(local/'exposed.json');require(set(exposed['modules'])=={'gold','gate'},'Intact source event machines required')
    models=[exposed['modules'][side]for side in('gold','gate')]
    storage=[event.event_storage(s,m,b)[0]for s,m,b in zip(source,models,bits)]
    event_pairs,all_bits,init=original.history_mapping(models,storage,source_pairs)
    correspondence=read(local/'initial_correspondence.json')
    require(correspondence['source_mapping']==[list(p)for p in source_pairs]
            and correspondence['state_mapping']==[list(p)for p in event_pairs]
            and correspondence['all_initial_valuations_covered']is True
            and correspondence['unknown_source_bits_per_side']==len(bits[0])-len(known[0]),
            'Full original initialized source/history correspondence required')
    known_source={i:known[0][b]for i,b in enumerate(bits[0])if b in known[0]}
    require((local/'contract.sv').read_text()==event.contract_source(models[0],source_pairs,known_source),
            'Original full miter/initial pairing/arbitrary input contract changed')
    require('SAT proof finished - no model found: SUCCESS!'in(local/'domain_defined.log').read_text(),
            'Original complete all-output/all-next-state definedness theorem is mandatory')
    expected={'source_state_bits':len(bits[0]),'source_known_initial_bits':len(known[0]),
        'event_state_bits':len(all_bits[0]),'event_known_initial_bits':len(init[0])}
    inputs=[local/'exposed.json',local/'contract.sv',local/'initial_correspondence.json',
            *[local/side/name for side in('golden','revised')for name in('source.json','event.json','event.ys')],
            *[local/(name+extension)for name in('domain_defined','outputs_equal','next_equal')for extension in('.ys','.log')]]
    bindings={str(p):sha(p)for p in inputs}
    return expected,[list(p)for p in source_pairs],bindings


def unchanged(bindings):
    require(all(sha(path)==value for path,value in bindings.items()),'Actual original source/miter/init/proof/tool changed during negative confirmation')


DEPTH_SCHEDULE = (3, 8, 64)
ACCELERATOR_WALL_LIMIT_SECONDS = 180


def remaining_wall(deadline):
    remaining = int(deadline - time.monotonic())
    require(remaining >= 1, 'Bounded prefix accelerator total wall deadline exhausted')
    return min(55, remaining)


def discover_prefix(model, pairs, export, smtbmc, z3, work, deadline):
    environment = dict(os.environ,
        PATH=str(z3.parent) + os.pathsep + str(smtbmc.parent) + os.pathsep + os.environ.get('PATH', ''))
    attempts = []
    for steps in DEPTH_SCHEDULE:
        smt = work / ('SMT_depth_' + str(steps).zfill(4))
        smt.mkdir()
        wall = remaining_wall(deadline)
        solver_seconds = min(45, max(1, wall - 10))
        command = [sys.executable, '-B', str(smtbmc), '-s', 'z3', '-t', f'0:{steps}:{steps}',
            '--timeout', str(solver_seconds), '--presat', '--noprogress',
            '--dump-vcd', str(smt / 'solver_trace.vcd'), '--dump-yw', str(smt / 'solver_trace.yw'),
            '--dump-smtc', str(smt / 'solver_trace.smtc'),
            '--dump-smt2', str(smt / 'solver_query.smt2'), str(export / 'model.smt2')]
        code = bounded(command, smt, 'solver', environment, wall)
        text = (smt / 'solver.log').read_text()
        if code == 0 and 'Status: PASSED' in text and 'Status: FAILED' not in text:
            attempts.append({'requested_smt_steps': steps,
                'decision': 'bounded_prefix_has_no_output_witness', 'equivalence_proven': False,
                'qualification_credit': 0, 'solver_log_sha256': sha(smt / 'solver.log')})
            write(work / 'depth_attempts.json', attempts)
            continue
        require(code == 1 and 'Status: FAILED' in text and 'Assert failed in event_contract:' in text,
                'Incomplete or inconclusive bounded prefix; do not retry at a deeper bound')
        require(all((smt / name).is_file() and (smt / name).stat().st_size > 0
                    for name in ('solver_trace.vcd', 'solver_trace.yw', 'solver_trace.smtc')),
                'Complete actual source/init/input witness files required')
        candidate = trace.map_candidate(model, pairs, smt / 'solver_trace.vcd', steps)
        attempts.append({'requested_smt_steps': steps,
            'decision': 'candidate_requires_independent_original_SAT',
            'failure_smt_step': candidate['failure_smt_step'],
            'actual_prefix_steps': candidate['original_SAT_steps'],
            'equivalence_proven': False, 'qualification_credit': 0,
            'solver_log_sha256': sha(smt / 'solver.log')})
        write(work / 'depth_attempts.json', attempts)
        return candidate
    raise ValueError('No output witness through the bounded depth schedule; no equivalence claim')


def reachable_output_counterexample(output,yosys,timeout):
    local=Path(output);work=local/'negative_witness';work.mkdir(exist_ok=False)
    wall_seconds=min(55,max(1,int(timeout)));solver_seconds=min(45,max(1,wall_seconds-10))
    try:
        deadline=time.monotonic()+min(ACCELERATOR_WALL_LIMIT_SECONDS,max(1,3*int(timeout)))
        expected,pairs,source_bindings=original_scope(local)
        yosys,smtbmc,z3,tool_bindings=tools_for(yosys)
        bindings={**source_bindings,**tool_bindings}
        export=work/'SMT_export';export.mkdir()
        for name in('exposed.json','contract.sv'):shutil.copyfile(local/name,export/name)
        script='\n'.join(['read_json exposed.json','read_verilog -formal -sv contract.sv','hierarchy -check -top event_contract',
            'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert',
            'select -assert-count 5 w:gold_state w:gate_state w:gold_all_state w:gate_all_state w:started',
            'setattr -set keep 1 w:gold_state w:gate_state w:gold_all_state w:gate_all_state w:started',
            'write_json miter_before.json','chformal -assert -remove','add -assert outputs_equal','formalff -ff2anyinit',
            'dffunmap; check -assert','write_json scout_miter.json','write_smt2 model.smt2',''])
        (export/'export.ys').write_text(script)
        require(bounded([str(yosys),'-s','export.ys'],export,'export',wall_seconds=remaining_wall(deadline))==0,'Complete original miter SMT export held')
        before=read(export/'miter_before.json')['modules']['event_contract'];after=read(export/'scout_miter.json')['modules']['event_contract']
        audit=miter_scope.validate(before,after,expected);write(work/'miter_scope.json',audit)
        smttext=(export/'model.smt2').read_text()
        require('; yosys-smt2-clock 'not in smttext,'Source clocks must remain arbitrary ordinary event inputs')
        candidate=discover_prefix(after,pairs,export,smtbmc,z3,work,deadline)
        write(work/'candidate.json',candidate)
        trace.validate_initial(before,candidate['initial_state'],pairs)
        sat=work/'original_SAT';sat.mkdir()
        for name in('exposed.json','contract.sv'):shutil.copyfile(local/name,sat/name)
        (sat/'replay.ys').write_text(trace.sat_script(before,candidate))
        code=bounded([str(yosys),'-s','replay.ys'],sat,'sat',wall_seconds=remaining_wall(deadline))
        confirmed=trace.confirm_sat(before,candidate,sat,code)
        require(all((sat/n).read_bytes()==(local/n).read_bytes()for n in('exposed.json','contract.sv')),
                'Independent original SAT must use byte-exact intact original machines and miter')
        unchanged(bindings)
        artifact_bindings={str(p.relative_to(work)):{'sha256':sha(p),'size':p.stat().st_size}for p in sorted(work.rglob('*'))if p.is_file()}
        write(work/'receipt.json',{'profile':PROFILE,'decision':'confirmed_original_initialized_output_counterexample',
            'method':'SMT_stimulus_plus_independent_original_SAT',
            'counterexample':True,'equivalence_proven':False,'scope':expected,'source_mapping':pairs,
            'original_source_miter_init_bindings':source_bindings,'actual_tool_bindings':tool_bindings,
            'source_model_or_positive_domain_changed':False,'source_clock_reset_assumptions_added':[],
            'candidate_sha256':sha(work/'candidate.json'),'miter_scope_sha256':sha(work/'miter_scope.json'),
            'original_SAT_confirmation':confirmed,'artifacts':artifact_bindings,'automatic_retry':False})
        return True
    except(Exception)as exc:
        write(work/'hold.json',{'profile':PROFILE,'decision':'hold','counterexample':False,'equivalence_proven':False,
            'reason':type(exc).__name__+': '+str(exc),'automatic_retry':False})
        # A failed accelerator must never remove the existing ordinary Yosys
        # initialized output search. This is a distinct unchanged algorithm,
        # not a retry or a positive proof inferred from bounded search.
        try:
            expected,pairs,source_bindings=original_scope(local)
            actual_yosys=executable(str(yosys))
            if not original.reachable_output_counterexample(local,str(actual_yosys),timeout):
                return False
            unchanged(source_bindings)
            search=read(local/'reachable_output_search.json')
            require(search['counterexample']is True and search['equivalence_proven_by_search']is False,'Actual original initialized SAT output witness required')
            names=[p for p in local.iterdir()if p.is_file()and p.name.startswith(('startup_outputs','reachable_outputs','output_witness','reachable_output_search'))]
            write(work/'receipt.json',{'profile':PROFILE,'decision':'confirmed_original_initialized_output_counterexample',
                'method':'unchanged_original_generic_initialized_SAT_search','counterexample':True,'equivalence_proven':False,
                'scope':expected,'source_mapping':pairs,'original_source_miter_init_bindings':source_bindings,
                'actual_tool_bindings':{str(actual_yosys):sha(actual_yosys)},
                'original_generic_search_bindings':{str(p):sha(p)for p in names},
                'accelerator_hold_sha256':sha(work/'hold.json'),'source_model_or_positive_domain_changed':False,
                'source_clock_reset_assumptions_added':[],'automatic_retry':False})
            return True
        except(Exception)as old_error:
            write(work/'original_search_hold.json',{'profile':PROFILE,'decision':'hold','counterexample':False,
                'equivalence_proven':False,'reason':type(old_error).__name__+': '+str(old_error),'automatic_retry':False})
            return False
