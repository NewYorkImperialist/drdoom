"""retuse: how many bytes of a function's return value its callers in the original binary read."""

import pytest

from drdoom.retuse import CodeRange, return_use
from tests.helpers import original

SRC = r"""
int g1, g2, g3;

__attribute__((noinline)) int f_used(int x) { return x * 3 + 1; }
int caller_uses(int x) { return f_used(x) + 2; }

__attribute__((noinline)) int f_ignored(int x) { g1 = x; return x * 7; }
void caller_ignores(int x) { f_ignored(x); g2 = x; }

__attribute__((noinline)) int f_passed(int x) { return x ^ 5; }
__attribute__((noinline)) int mid(int x) { g3 = x; return f_passed(x); }
int top(int x) { return mid(x) - 1; }

__attribute__((noinline)) long f_wide(long x) { return x * 5; }
long caller_wide(long x) { return f_wide(x) + 9; }

__attribute__((noinline)) int f_uncalled(int x) { return x + 1; }
"""


@pytest.fixture(scope="module", params=["aarch64-macho", "x86_64-elf"])
def image(request):
    return original(SRC, request.param)


def use(image, name):
    funcs = {f.addr: CodeRange(f.addr, image.read(f.addr, f.size)) for f in image.functions.values()}
    return return_use(image.arch, image.symbols[name], funcs)


def test_caller_reads_return_value(image):
    u = use(image, "f_used")
    assert u.sites == 1 and u.width == 4


def test_caller_ignores_return_value(image):
    u = use(image, "f_ignored")
    assert u.sites == 1 and u.width == 0


def test_value_passed_up_through_tail_call(image):
    # mid returns f_passed's result unchanged (a tail call); top reads mid's result.
    u = use(image, "f_passed")
    assert u.sites >= 1 and u.width == 4


def test_wide_return(image):
    assert use(image, "f_wide").width == 8


def test_no_callers(image):
    u = use(image, "f_uncalled")
    assert u.sites == 0 and u.width == 0
