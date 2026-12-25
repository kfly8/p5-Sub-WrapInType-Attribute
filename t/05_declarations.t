use strict;
use warnings;
use Test2::V0;

# The attribute is declared after the block of the import
{ use Sub::WrapInType::Attribute pkg => 'Later' }
{
    package Later;
    use Types::Standard -types;
    sub number :WrapSub([] => Int) { 'not a number' }
    sub method :WrapMethod([] => Int) { 'not a number' }
}

isa_ok \&Later::number, ['Sub::WrapInType'], 'a later sub is wrapped';
isa_ok \&Later::method, ['Sub::WrapInType'], 'a later method is wrapped';
like dies { Later::number() }, qr/Int/, '... and checked';

{
    package Own;
    our @seen;
    sub MODIFY_CODE_ATTRIBUTES { push @seen, @_[2 .. $#_]; grep { $_ ne 'Local' && $_ ne 'Unknown' } @_[2 .. $#_] }
    sub before :Local {}
    use Sub::WrapInType::Attribute;
    use Sub::WrapInType::Attribute;
    use Types::Standard -types;
    sub after :Local {}
    sub wrapped :WrapSub([] => Int) { 1 }
    sub both :Local :WrapSub([] => Int) { 2 }
}

is \@Own::seen, [qw(Local Local Local)], 'the handler of the package receives the other attributes';
isa_ok \&Own::wrapped, ['Sub::WrapInType'], 'WrapSub with an own handler';
is Own::both(), 2, 'both attributes on one sub';

done_testing;
