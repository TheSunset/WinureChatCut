/**
 * License for programmatically and manually incorporated
 * documentation aka. `JSDoc` from https://github.com/nodejs/node/tree/master/doc
 *
 * Copyright Node.js contributors. All rights reserved.
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to
 * deal in the Software without restriction, including without limitation the
 * rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
 * sell copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
 * IN THE SOFTWARE.
 */

// NOTE: These definitions support Node.js and TypeScript 5.8+.

// Reference required TypeScript libraries:
/// <reference lib="es2020" />
/// <reference lib="esnext.disposable" />
/// <reference lib="esnext.float16" />

// Iterator definitions required for compatibility with TypeScript <5.6:
/// <reference path="./cb921cc180e03324934cce64.d.ts" />

// Definitions for Node.js modules specific to TypeScript 5.7+:
/// <reference path="./99556c9cdd203f4509fe521f.d.ts" />
/// <reference path="./b5201dbd7c75fc62967b4c97.d.ts" />

// Definitions for Node.js modules that are not specific to any version of TypeScript:
/// <reference path="./c7e754e415cff54782cd25be.d.ts" />
/// <reference path="./08168f2d0314e4dca85356e2.d.ts" />
/// <reference path="./fbbbde4634285f9e86a29388.d.ts" />
/// <reference path="./2dbaf1ebfef92c8a2329a823.d.ts" />
/// <reference path="./d5a555fd9708381aa5fb11dd.d.ts" />
/// <reference path="./a4b6df70a4e4879af2d26ea4.d.ts" />
/// <reference path="./b81cb6047b8f8c84737db32a.d.ts" />
/// <reference path="./f672d7efc43583895966de3f.d.ts" />
/// <reference path="./8d1526152b5444c0c2fe862c.d.ts" />
/// <reference path="./1da53d94f33161fe39aa78d9.d.ts" />
/// <reference path="./db6ded0815d6067c66908b54.d.ts" />
/// <reference path="./68f699053707f3c1233cd939.d.ts" />
/// <reference path="./8112483d4ae8966c2aa13926.d.ts" />
/// <reference path="./5e6380ac5b262b12b3e3d4fe.d.ts" />
/// <reference path="./0e35f087c517aa02eab59ce1.d.ts" />
/// <reference path="./5f44605b882872a4c9d32899.d.ts" />
/// <reference path="./5914a49ed7b822df3836c686.d.ts" />
/// <reference path="./dab14d4b254d7f39836ed6b3.d.ts" />
/// <reference path="./ec6d7e48692ecd146ed56f0a.d.ts" />
/// <reference path="./25acb80c702667e4b628742d.d.ts" />
/// <reference path="./8f919a25bbba313e6aeef1e9.d.ts" />
/// <reference path="./3cd13c54a34db1a9aeaf7b85.d.ts" />
/// <reference path="./0e0d949c663b4ed4e471afec.d.ts" />
/// <reference path="./527c02971a2f0a09353e9c2e.d.ts" />
/// <reference path="./0f3713bee3c1ac7308a7df31.d.ts" />
/// <reference path="./9297e28b7168c8e58c8eb95e.d.ts" />
/// <reference path="./28c7f3b33f4812502862966e.d.ts" />
/// <reference path="./0ddfa4768ec769213a7c3fd1.d.ts" />
/// <reference path="./7dd48a72b1fc5c045f3950fd.d.ts" />
/// <reference path="./5b766b1ffde68f573ea0ac6e.d.ts" />
/// <reference path="./278c76a43b2003102f8dc17f.d.ts" />
/// <reference path="./f006fbacb598bab2d6bce6c7.d.ts" />
/// <reference path="./f9802147750e7eb517e4e171.d.ts" />
/// <reference path="./2da5095aa98d3617b0868b88.d.ts" />
/// <reference path="./ddbcf957d32978b4b9bc0408.d.ts" />
/// <reference path="./d787443b247724a26bad59cc.d.ts" />
/// <reference path="./edac8d3761d16f2948de8dd1.d.ts" />
/// <reference path="./d3a3ab16e87a3cf6f81447d8.d.ts" />
/// <reference path="./3df168af113b68c096b0b232.d.ts" />
/// <reference path="./de6a21c258eccc27534cbac2.d.ts" />
/// <reference path="./ccee5b45b1610adb5ab5eadb.d.ts" />
/// <reference path="./3c3f8b627827241a3615c032.d.ts" />
/// <reference path="./113606ee9cf3743f34e4b2b4.d.ts" />
/// <reference path="./8aad1623a29fbe29805b248b.d.ts" />
/// <reference path="./d41d2e0d91aff4c731672090.d.ts" />
/// <reference path="./df8e75ac7c4ab9173b5c9efa.d.ts" />
/// <reference path="./c2d6f1d6cabb76af8c89a507.d.ts" />
/// <reference path="./c84f9c48078a3ed3809d67f0.d.ts" />
/// <reference path="./3a124ef07eed777e46fe41d5.d.ts" />
/// <reference path="./a1e0295be3d64d8f00093961.d.ts" />
/// <reference path="./6c9892bc610428524fc40f06.d.ts" />
/// <reference path="./dce5f83002c457f87a29c62d.d.ts" />
/// <reference path="./1e3b2d8a556c43ca11376e77.d.ts" />
/// <reference path="./60ae0465c4dc24da55fb22f0.d.ts" />
/// <reference path="./33a462d7bc71f8bb745314bd.d.ts" />
/// <reference path="./c447db18eddc7416462a88ab.d.ts" />
/// <reference path="./d43067b8db520b286ac0e77d.d.ts" />
/// <reference path="./0b5eeca3aa8927c3ef2a1f10.d.ts" />
/// <reference path="./44a70a4ca6898f6eb831832e.d.ts" />
/// <reference path="./a70f4179dc1588f668ff0290.d.ts" />
/// <reference path="./ec8476640adf84b706b3bd00.d.ts" />
/// <reference path="./8ff76620b610216996935611.d.ts" />
