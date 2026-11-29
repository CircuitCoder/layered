#show html.elem.where(tag: "section"): it => {
  if it.attrs.at("role", default: none) == "doc-endnotes" {
    html.elem("div", attrs: it.attrs + (class: "footnotes"), it.body)
  } else { it }
}

#set document(title: "如果我们有 NP = P 的非构造证明呢？", keywords: ("胡说八道"))

前在群友的群里暴论即使有了 NP=P 的非构造证明也没啥用。谈论自己不懂的东西有很大概率过几天就被打脸了，这次也不例外。 一个 NP=P 的非构造证明可以总结为一个 3SAT 的算法的存在性本身的证明，但是不包含这个算法的构造。直觉上，既然没有构造那就没法实际使用，所以我们安全了！ Or is it?

这里“构造”广义上指给出具体算法、例子或 Existential witness ，狭义上指使用常见理论的直觉主义版本的证明（例如 IZF，IPA）。对称的，非构造指的主要是使用了排中律等“选择原则”生成最终存在性的证明。

== Universal Search

只要有 NP = P，对于任意 NP 搜索问题，套一个 Dovetailing 的 Universal Search 算法就可以得到一个具体的多项式时间的搜索。

考虑用 Universal Search 搜索 3SAT 的赋值（或者任何 NP 问题的 Proof string）。给定任意图灵机的编码和枚举（例如自然数） ${M_i | i in NN}$，假设常数模拟 Overhead，令 $V(x, y)$ 检查 $y$ 是否是 $x$ 的一个赋值。对于输入 $x$，进行如下迭代，在第 $j$ 步：
- 对于前 $j$ 个图灵机 ${ M_i | i < j }$，模拟 $V(x, -) compose M_i(x)$，最多模拟 $j - i$ 步。
- 如果有任何一个图灵机停机并检查完成无误 #footnote[检查必须也要包含进 $j$ 步的时间限制里，要不然会额外多一个 $2^k "poly"(n)$ 的检查开销出来]，那么我们搜到了这样的一个赋值，否则继续。

因为我们假设了 NP = P，那么一定存在一个图灵机 $M_(i^*)$ 可以在多项式时间 $T(n) in cal(O)("poly"(n))$ 内搜到赋值并完成检查（检查本身是多项式的）。因此 Universal Search 的迭代数 $k <= i^* + T(n)$，注意到 *$i^*$ 是一个常数*，总运行时间：

$
  sum_(j = 1)^k sum_(i = 0)^j j - i = cal(O)(k ^ 3) = cal(O)((i^* + T(n))^3) = cal(O)(T(n)^3)
$

所以我们得到了一个 NP 搜索问题的多项式算法，虽然这里有一个三次方#footnote[在模拟的时候限制步数 $2^(j - i)$，或者任何一个 weight function $p$ 满足 $sum p(M_i) <= 1$, 运行限制 $2^j p(M_i)$ 步的话，可以恢复出来 Levin's Universal Search 里面线性的复杂度 $cal(O)(T(n))$，不过同样有一个巨大常数，长相差不多是一个 $O(1) M^* T(n)$]。

套 Universal Search 的一个问题是，只能构造出来*搜索*算法，而 NP 要求的是*判定*问题。一个多项式时间的 P 算法不仅要在多项式时间内 Accept，还要在多项式时间内 Reject，把 3SAT 套进 Universal Search 的一个结果是，如果喂进去不 SAT 的输入，朴素的 Universal Search 是不会停机的，然后也没有一个好办法去给一个 Deadline 把仿真杀掉。

== Hardness of searching proofs

那么对于 $L in "NP" inter "coNP"$ 这个方法够用了吗？

对于随便一个语言 $L in "NP"$ (或者 $"coNP"$)，根据定义，存在一个多项式复杂度的 Verifier。如果 $L in "P"$，*这不一定代表对于给定的 Verifier，存在多项式时间的 Proof searcher*。

3SAT 是一个比较特殊的情况：可以把任意多项式判定算法变成自然的 Verifier 的 Proof 搜索算法#footnote[逐个爆搜变量赋值即可：问判定算法 $x_0 = 0$ 的时候是否 SAT，如果 UNSAT 那就是 $x_0 = 1$, etc.]。再加上 3SAT 是 NPC 的，所以其他 NP 判定问题 L 可以穿过 3SAT 也得到一个 Verifier $V_L^*$ 以及 $V_L^*$ 的多项式 Proof searcher 算法。

如果我们只知道 $P = "NP" inter "coNP"$，$"NP" inter "coNP"$ 目前没有已知的完备问题。所以这个流程只能逐个问题考虑：如果一个特定的问题 $L in "NP" inter "coNP"$ 有自然的 Search-to-decision reduction，那么套进 Universal Search 里可以工作，否则还是不行。

不过如果我们知道 $"NP" = "P"$，那么 $"coNP" = "P"$，我们可以通过 3SAT 和 TAUT 分别造出两侧 Verifier 的 Proof searcher，此时对于 $L in "NP" inter "coNP"$ 这个 Universal search 算法确实够用了。

== Hutter Search

可以发现很多上述的问题都来自 Verifier。能不能不需要 Verifier？

Hutter Search 在枚举 $M_i$ 的同时，还枚举 $M_i$ 作为*判定算法*的 Soundness proof。这样我们就不需要一个 Verifier 了：$M_i$ 这里的角色不是一个 Proof search，而是整个判定算法。

这个方法的问题是，首先需要一个愿意接受的理论和证明系统。即使我们选一些非常常见的不会导致什么问题的系统（e.g. ZFC + 自然演绎）,NPC 问题的多项式算法的存在性也不一定保证这个算法本身的正确性是可以被证明的。例如，可能存在如下情况：ZFC 可以证明存在一个 3SAT 的多项式判定算法，但是任何 3SAT 的多项式判定算法的正确性在 ZFC 下都不可证明。

事实上对于任意理论 $T$，我们总能构造一个 3SAT 算法，其正确性无法被 $T$ 证明：

#quote(block: true)[
  假设 $S(x)$ 是暴力搜索 SAT 的算法。对于任意长度为 $n$ 的输入，枚举 $T$ 内长度小于 $n$ 的 $bot$ 的证明。如果没有找到，输出 $S(x)$，否则输出 $not S(x)$
]

假设 $"Con"(T)$，这个算法是对的，但是正确性无法在 $T$ 内证明。所以加强理论也不能自动解决这个问题。

== Conclusion

总之，对于一个 NP = P 的非构造证明，还是没办法直接就把所有 NP 问题爆破了。不过还是能够通过 Universal Search 得到不少问题的多项式时间算法，具体来说是那些 $"NP" inter "coNP"$ 内的问题，比如 FACTOR.

#html.hr()
