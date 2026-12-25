"""Run deterministic reset closure; preserve reports and exact source hashes."""
import argparse
import hashlib
from datetime import datetime
from pathlib import Path


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--case', choices=['all', 'stopped_clock_reset', 'reset_phase_sweep', 'overlapping_controls'], default='all')
    a = p.parse_args()
    root = Path(__file__).resolve().parents[1]
    here = root/'verification'
    top = 'tt_um_aalu'
    sources = sorted((root/'src').glob('aalu_*.v')) + [root/'src'/f'{top}.v']
    extras = [Path(__file__), here/'test_tt_reset_final.py', here/'test_tt_wrapper.py', here/'isa.py', here/'pinmap_model.py']
    out = root/'reports'/'simulation'/'tt_reset_final'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    out.mkdir(parents=True)
    (out/'configuration.txt').write_text(str(vars(a))+'\n')
    (out/'hashes.txt').write_text('\n'.join(f'{x.relative_to(root).as_posix()} {hashlib.sha256(x.read_bytes()).hexdigest()}' for x in sources+extras)+'\n')
    print(out, flush=True)
    from cocotb_tools.runner import get_runner, get_results
    r = get_runner('icarus')
    r.build(sources=sources, hdl_toplevel=top, build_dir=out, always=True, timescale=('1ns','1ps'))
    kw = {} if a.case == 'all' else {'testcase': a.case}
    result = r.test(hdl_toplevel=top, test_module='test_tt_reset_final', test_dir=here, build_dir=out, results_xml=str(out/'results.xml'), **kw)
    total, failed = get_results(result)
    # get_results does not necessarily exclude skipped tests; count them explicitly.
    import xml.etree.ElementTree as ET
    tests = list(ET.parse(result).iter('testcase'))
    passed = [t for t in tests if not any(t.find(x) is not None for x in ('failure','error','skipped'))]
    expected = {'stopped_clock_reset','reset_phase_sweep','overlapping_controls'} if a.case == 'all' else {a.case}
    names = {t.get('name') for t in passed}
    ok = failed == 0 and len(passed) == len(expected) and names == expected
    msg = f'{"PASS" if ok else "FAIL"}: {len(passed)} passing tests, {failed} failures, expected {sorted(expected)}'
    (out/'summary.txt').write_text(msg+'\n')
    print(msg)
    return int(not ok)

if __name__ == '__main__':
    raise SystemExit(main())
